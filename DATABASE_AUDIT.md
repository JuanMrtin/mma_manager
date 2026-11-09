# AUDITORÍA DE LA BASE DE PELEADORES — progreso liga a liga

Trabajo por sesiones. Cada liga se revisa a fondo: campeones reales, borrar
fantasmas y duplicados, añadir el roster actual, corregir récords.

**Estado: 2.983 peleadores** en la base inicial (3.000 menos 11 clones de la Contender y 6 duplicados), con nombres reales: ver "Vuelta a los nombres reales". Al crear una carrera el mundo se rellena hasta 50 por división (unos 6.700). Desde noviembre de 2026 el mundo
evoluciona cada año: ver el final de este documento.
Copia de seguridad previa a la primera edición en el scratchpad de la sesión.

---

## Cómo se detecta un peleador fantasma

Patrón descubierto revisando WOW y confirmado contra fuentes:

1. **`nickname` == su propio apellido** → casi siempre generado.
   Ej.: `"Marc Gervera", nickname: "Gervera"`, `"Mikolaj Grozdiev", nickname: "Grozdiev"`.
2. **`nickname` vacío** → sospechoso, sobre todo si hay un nombre parecido en la liga.
3. **Nombre casi idéntico a otro de la misma liga** → variante corrupta.
4. **El apodo de un peleador real convertido en persona aparte.**
   Ej.: Miguel Ángel Lozano se apoda "Colombo" → la base tenía además
   `David Colombo`, `Jonathan Colombo` y `Miguel Palombo`.
5. **Récord absurdo para su puesto** → un "campeón" con 1-0.

Los peleadores reales tienen apodos que coinciden con la realidad
(`Nikolay Grozdev` → "Slick Nick" ✓, `Fabià Sintes` → "El Potro Menorquín" ✓).

### Magnitud pendiente en el resto de la base
- **812** peleadores con apodo == su propio apellido
- **161** sin apodo
- **233** pares de nombres casi idénticos dentro de una misma liga
- **29** nombres exactamente repetidos entre dos ligas distintas

---

## ✅ WOW FC — REVISADA (sesión 1)

Fuentes: [wowmma.com/mma-campeones](https://www.wowmma.com/mma-campeones),
[Wikipedia WOW FC](https://es.wikipedia.org/wiki/The_Way_of_Warriors_FC),
resultados de WOW 30 Lisboa y WOW 31 Madrid.

**Hallazgo de fondo:** WOW tiene **6 divisiones**, no 8. La base inventaba
campeones en peso medio, wélter y pesado, que no reparten título.

### Campeones — antes → después
| división | base tenía | realidad |
|---|---|---|
| Mosca | Fabia Sintes | ✅ correcto (récord 11-3 → **10-3**) |
| Pluma | Nikolay Grozdev | ✅ correcto (récord 6-2 → **11-2**) |
| Ligero | Brian Hooi | ❌ → **Umakhan Ibragimov** (le noqueó en WOW 31, 6-jun-2026) |
| Gallo | Oriol Garcia | ❌ → **vacante** |
| Semipesado | Enoc Solves Torres | ❌ → **vacante** (se retiró tras WOW 29) |
| Medio | Borja Jurado | ❌ **no existe ese título** |
| Wélter | Óscar Ramos | ❌ **no existe ese título** |
| Pesado | Bukhula Oniani (1-0) | ❌ **no existe ese título** |

### Decisión de diseño sobre campeones
El juego necesita un campeón por división para que funcione la progresión de
carrera. En las divisiones donde WOW **sí** reparte título se ha puesto el
campeón real; en las que no (medio, wélter), **el mejor de la división**.
La división de **peso pesado se ha eliminado**: WOW no tiene ese título ni
aparece en ninguna cartelera reciente. Quedan **7 divisiones, 205 peleadores**.

| división | campeón | origen |
|---|---|---|
| Mosca | Fabià Sintes | título real |
| Pluma | Nikolay Grozdev | título real |
| Ligero | Umakhan Ibragimov | título real |
| Gallo | Brett Johns | mejor de la división (título vacante) |
| Semipesado | Enoc Solves Torres | mejor de la división (título vacante) |
| Medio | Borja Jurado | mejor de la división (no hay título) |
| Wélter | Siyar Bahadurzada | mejor de la división (no hay título) |

### Peleadores añadidos de las carteleras reales (5)
`Gonzalo Gonzalez` (venció a Cervera en WOW 27), `Cristian Falcon` (perdió con
Cervera en WOW 31), `Rafael Saraiva` (ante Esteche en WOW 31),
`Bruno Carvalho` (medio, WOW 31), `Pepe Garcia` (WOW 31).

### Peso pesado eliminado (5)
`Bukhula Oniani`, `Amiran Liparteliani`, `Renato Rangel`, `Eduardo Riego`,
`David García` — división inexistente en WOW.

### Fantasmas eliminados (6)
`David Colombo`, `Jonathan Colombo`, `Miguel Palombo` (los tres del apodo de
Miguel Ángel Lozano), `Marc Gervera`, `Mikolaj Grozdiev`, `Rafael Sintes`.

### Otras correcciones
- `Miguel Angel Lozano`: apodo "El Lobo" → **"Colombo"**, récord → **8-1**
- `Marc Cervera`: gallo → **pluma**, apodo → "Iron", récord → **10-4**
- `Zé Machado` marcado como aspirante (campeón **interino** de pluma tras WOW 30)

### Pendiente de decidir en WOW
- `Arturo Bussoletti` (medio) vs `Vincenzo Bussolotti` (gallo, real, peleó en
  WOW 30): sospechoso pero sin confirmar. **No se ha borrado.**
- `Abdul Karim Badakhshi` / `Hecher Badakhshi`, `Jonatan Garcia` /
  `Jonathan García` / `Jonathan Garcia`, `Seyo Camara` (¿"Seydi Camara"?):
  sin verificar.
- Enoc Solves: la web oficial aún le lista como campeón, Wikipedia dice
  retirado. Se ha optado por vacante.

---

## ✅ UFA (UFC) — REVISADA (sesión 2)

Fuente: **[ufc.com/rankings](https://www.ufc.com/rankings)** (oficial).

**La base estaba muy bien construida.** El detector de fantasmas dio **29 falsos
positivos** (Ankalaev, Johnny Walker, Sean Brady, Evloev, Morales… reales, solo
que sin apodo famoso) y **ningún fantasma real**. Conclusión importante: los
peleadores inventados están en las ligas regionales, no en UFC.

- **7 de 8 campeones ya eran correctos.** El único fallo: peso ligero, donde la
  base tenía a Ilia Topuria y el campeón real es **Justin Gaethje** (Topuria
  pasa a #1).
- **80 puestos corregidos** sincronizando los 8 rankings completos (campeón +
  top 15) con la web oficial.
- **6 rankeados oficiales añadidos** que faltaban: Aleksandar Rakić (#11 HW),
  Gregory Rodrigues (#11 MW), Tom Nolan (#13 LW), Patricio Pitbull (#15 FW),
  Marcus McGhee (#15 BW), Edgar Chairez (#15 FLW).

⚠️ **Aviso metodológico:** una primera búsqueda devolvió datos de 2025 y decía
que los campeones eran Chimaev y Pereira. Casi corrompo la base "corrigiendo"
lo que ya estaba bien. **Verificar siempre contra la fuente oficial, nunca
contra un resumen de buscador.**

---

### Récords — ESTADO REAL
**Solo 10 récords verificados en toda la base.** Los ~2.646 restantes siguen
tal cual estaban y NO se han comprobado.

Corregidos en UFA contra ufcstats.com / ufc.com:

| peleador | tenía | real |
|---|---|---|
| Carlos Ulberg | 11-1 | **15-1** |
| Sean Strickland | 30-6 | **31-7** |
| Justin Gaethje | 25-5 | **28-5** (21 KO) |
| Ilia Topuria | 17-0 | **17-1** (perdió con Gaethje, UFC Freedom 250) |
| Khamzat Chimaev | 14-1 | **15-1** |
| Alex Pereira | 11-3 | **13-4** |

Correctos ya: Tom Aspinall 15-3 ✓

La base parece una instantánea de finales de 2024 / principios de 2025: los
rankings estaban razonablemente al día pero los récords se quedaron atrás.
**Hay que revisar los récords división por división en todas las ligas.**

⚠️ Los peleadores **añadidos** por mí (5 en WOW, 6 en UFA) llevan récord
aproximado, no verificado uno a uno.

---

## ✅ Pasada estructural en TODAS las ligas (sesión 2)

- **12 duplicados entre ligas eliminados.** Un peleador no puede estar en dos
  promotoras: se conservó la copia de la liga donde compite hoy.
- **6 fantasmas más eliminados**, solo los inequívocos (mismo nombre con
  variante ortográfica o de una letra):
  `Diego Levante` (AFL), `Magomed Gadzhiyev` (AMC), `Sergei Klyuev` (AMC),
  `Bartosz Lesko` (CW), `Zanzhar Zakirov` (ONE), `Amru Magomedov` (PFL).
- **Ninguna división tiene ya dos campeones.** Verificado en las 17 ligas.
- **Ninguna división con 6+ peleadores se queda sin campeón.** La única que
  faltaba, PFL peso mosca, tiene ahora a Alexandre Bezerra.

### Dudosos NO borrados (hacen falta ojos humanos o fuente mejor)
`David Herrera` / `David Pereira` (AFL) · `Kamil Magomedov` / `Amir Magomedov`
(AMC) · `Magomed Nurov` / `Magomed Muradov` (AMC) · `Ahmad Gasanov` /
`Gamid Gasanov` (AMC) · `Krzysztof Klaczek` / `Krzysztof Kulak` (CW) ·
`Selim Topuz` / `Selim Topuz Jr` (OKT) · `Arturo Bussoletti` (WOW).
Son apellidos daguestaníes y polacos muy comunes: pueden ser personas
distintas de verdad.

---

## ✅ RÉCORDS DE UFA — SINCRONIZACIÓN MASIVA (sesión 3)

Fuente en bloque: **[List of current UFC fighters](https://en.wikipedia.org/wiki/List_of_current_UFC_fighters)**,
descargada por secciones con la API (`?action=raw&section=N`). Mapa de
secciones: 9=HW, 10=LHW, 11=MW, 12=WW, 13=LW, 14=FW, 15=BW, 16=FLW.

**210 récords corregidos de 270.** Ejemplos del desfase que había:

| peleador | tenía | real |
|---|---|---|
| Alexander Volkov | 37-10 | 40-11 |
| Charles Oliveira | 34-10 | 37-11 |
| Kevin Holland | 26-11 | 29-15 |
| Modestas Bukauskas | 13-6 | 20-7 |
| Nathaniel Wood | 17-6 | 24-6 |
| Joshua Van | 11-1 | 17-2 |
| Tofiq Musayev | 16-3 | 24-6 |

Quedan **44 sin dato de referencia**: no aparecen en la lista oficial, así que
o han sido cortados de UFC o tienen otra grafía. **Pendiente de revisar.**

### Truco reutilizable
`ufcstats.com` NO sirve por WebFetch (solo HTTP, y la herramienta fuerza
HTTPS). Tapology da 402. La API de Wikipedia por secciones sí funciona y es la
vía más rápida para récords en bloque.

---

## ✅ ONE / RIZIN / RISING (sesión 3)

**ONE mapea sus divisiones por PESO, no por nombre, y está bien hecho.** ONE
llama "peso pluma" a las 155 lbs y el juego lo llama ligero: es el mismo peso y
el mismo campeón (Tang Kai). Verificados contra la lista oficial de campeones
de ONE: Christian Lee (185), Tang Kai (155), Enkh-Orgil Baatarkhuu (145),
Avazbek Kholmirzaev (135), Joshua Pacio (125) — **todos correctos**.

✅ **CORREGIDO: ONE SÍ tiene división de 170 lbs — es su peso LIGERO.**
En la sesión 3 se dio por hecho que no existía, a partir de una lista que la
omitía. Verificado contra
[List of ONE Championship champions](https://en.wikipedia.org/wiki/List_of_ONE_Championship_champions):
ONE tiene 9 divisiones (265, 225, 205, 185, **170**, 155, 145, 135, 125).
Los 14 peleadores de esa división estaban bien y **no se tocan**.

Campeones de ONE corregidos:
- **145 lbs: Elbek Alyshov** (campeón desde el 31-jul-2026). La base tenía a
  Enkh-Orgil Baatarkhuu, que pasa a #1.
- **265 lbs: Anatoly Malykhin se retiró el 15-may-2026.** Baja del ranking; el
  título pasa al mejor en activo (Shamil Erdogan).
- Títulos de 265, 225 y 205 vacantes desde mayo de 2026: se mantiene al mejor
  como campeón, según la regla acordada.

---

## ✅ UFA — RECONCILIACIÓN FINAL (sesión 4)

Cruce de los 270 de la base contra el roster oficial completo: **18 no
aparecían**. Desglose:

- **2 duplicados creados por mí** al añadir peleadores que ya existían con otra
  grafía: `Patricio Pitbull` (ya estaba como `Patricio Freire`) y
  `Gregory Rodrigues` (ya estaba como `Gregory Rodriguez`). **Fusionados**: se
  borró mi entrada y se pasó el puesto y el récord bueno a la original.
- **2 grafías alternativas** corregidas de récord: `Dooho Choi` (= Choi Doo-ho,
  17-4) y `Sharaputdin Magomedov` (= Sharabutdin Magomedov, 17-1).
- **14 restantes** (Gilbert Burns, Jailton Almeida, Michel Pereira,
  Rozenstruik, Andre Muniz…): **no se borran**. Las listas de Wikipedia que
  descargué pueden venir incompletas, y son peleadores conocidos de UFC. Hace
  falta confirmar si están cortados antes de eliminarlos.

**Lección:** antes de añadir un peleador hay que buscarlo por nombre
normalizado, no por coincidencia exacta. Dos veces creé duplicados por esto.

---

## ✅ Limpieza final de duplicados en TODA la base (sesión 3)

**19 eliminados:**
- 1 duplicado interno en UFA (`Aleksandar Rakic`, creado por error al añadirlo
  cuando ya existía con otra grafía)
- 18 entre ligas, conservando siempre la promotora de mayor nivel

Cuatro divisiones se quedaron sin campeón al quitar duplicados y se les
reasignó el mejor: RIZIN gallo (Shoko Sato), SHO wélter (Hernani Perpetuo),
SHO pluma (Taichi Aoi), SHO gallo (Nobuki Fujii).

### Estado verificado de la base
- **2.637 peleadores** (eran 2.674)
- **0 nombres repetidos** en toda la base
- **0 divisiones con más de un campeón**
- **0 divisiones pobladas sin campeón**

---

## ✅ RÉCORDS DE ONE, RIZIN, RISING Y WOW (sesión 4)

Fuente en bloque para ONE:
[List of current ONE fighters](https://en.wikipedia.org/wiki/List_of_current_ONE_fighters),
sección 5 por la API. **22 récords corregidos** (Shinya Aoki 48-11→49-12,
Jarred Brooks 20-3→21-6, Jeremy Miado 10-7→13-10, Hiroba Minowa 13-5→15-6…).
94 de la base no salen en el roster actual: o han salido de ONE o son otra
grafía. **Pendiente.**

**Campeones de RIZIN corregidos** (fuente:
[2026 in Rizin](https://en.wikipedia.org/wiki/2026_in_Rizin_Fighting_Federation),
que trae todas las carteleras del año con resultados):
- Ligero: era Ilkhom Nozimov → **Luiz Gustavo** (le noqueó en Rizin 53, R1)
- Mosca: era Yuki Motoya → Ougikubo → **Makoto Takahashi**, que ganó el título
  a Ougikubo en Rizin Landmark 14 el 6-jun-2026. El cinturón cambió dos veces:
  hay que mirar la cartelera MÁS RECIENTE, no la primera fuente que aparezca.
- Gallo: **Danny Sabatello**. ⚠️ Error mío de la sesión 3: al deduplicar le
  dejé en PFL por prioridad de liga, pero es el campeón gallo DE RIZIN.
  Devuelto a RIZIN.
- Pluma: Razhabali Shaydullaev ✅ ya era correcto

**Peleadora en división masculina:** `Ayaka Miura` figuraba como campeona de
peso mosca de RISING. Es peleadora (atomweight femenino de ONE). Eliminada; el
título pasa a Mizuki Tsuruoka. Se rastrearon 16 nombres femeninos conocidos y
era el único caso.

**WOW:** no publica rankings con récords, así que no hay fuente en bloque.
Verificados sus campeones uno a uno: Umakhan Ibragimov 10-2→**11-2**,
Brian Hooi 23-12→**23-13**, Brett Johns 20-3→**21-6**, Siyar Bahadurzada 24-8 ✅.

### ⚠️ PROBLEMA NUEVO DETECTADO: peleadores retirados
`Siyar Bahadurzada` compitió de 2001 a 2020 y `Brett Johns` hasta 2025, y los
dos figuran como campeones de WOW. La base incluye peleadores retirados como si
estuvieran en activo. **No se ha abordado**: haría falta comprobar la fecha del
último combate de cada uno, y no hay fuente en bloque para eso.

---

## 🔴 BUG ESTRUCTURAL GRAVE: RIZIN y RISING eran la MISMA liga

`manager.dart` fusiona etiquetas vía `tagAliases`, y `'RISING': ['RIZIN','RISING']`
significa que **las dos etiquetas son una sola liga dentro del juego**. La base
las trataba como promotoras separadas, cada una con sus 8 campeones.

Resultado: **6 divisiones con DOS campeones** cuando el juego las juntaba.
Las comprobaciones anteriores no lo detectaron porque agrupaban por *etiqueta*,
no por *liga*. Corregido: un solo campeón por división, el verificado contra las
carteleras de 2026, y el resto renumerado.

**Comprobadas las 16 ligas con sus alias** (`FIRST`←VFC/ONE, `PFL`←CFC,
`HEX`←OKT/OKTAGON, `N1`←M1, `GFN`←AMC, `KOC`←KSW, `ABYSS`←DEEP, `SFC`←ROAD):
ninguna otra tenía el problema.

⚠️ **Al verificar siempre por LIGA, no por etiqueta.**

También detectado: `Shogun Rua` figuraba como campeón semipesado y está
retirado desde 2024. Excluido de la elección de campeón.

---

## 🔴 LÍMITE REAL CON WOW: no hay récords públicos

Comprobado en esta sesión: ni la web de WOW, ni mma.es, ni spaceboxing publican
los récords de los peleadores en sus carteleras — solo nombres y resultados.
Tapology, que sí los tiene, devuelve 402.

Para los 197 peleadores de WOW sin verificar **no existe fuente en bloque ni
por cartelera**. Haría falta buscar uno a uno, y la mayoría son regionales sin
ficha pública. Es el techo de lo que se puede automatizar aquí.

### 🔴 ERROR CORREGIDO: el peso pesado de WOW SÍ existe
En la sesión 1 se eliminó la división de peso pesado de WOW (5 peleadores) por
no aparecer en ninguna cartelera reciente. **Era falso.** Las carteleras
confirman combates de peso pesado:
- **WOW 26 Bilbao:** Bukhula Oniani vs David García
- **WOW 19 Alicante:** Renato Rangel vs Eduardo Riego

Los 5 han sido **restaurados** desde la copia de seguridad. Campeón: Renato
Rangel. Lección: no eliminar una división por no verla en una muestra pequeña.

### ✅ PURGA FINAL DE WOW — 15 carteleras (sesión 5)

Recorridas **WOW 16, 17, 18, 19, 20, 21, 22, 24, 25, 26, 27, 28, 29, 30 y 31**
en la web oficial. De los 209 de la base:

- **134 confirmados reales** por aparecer en cartelera
- **24 eliminados**: sin aparecer en ninguna **Y** con el apodo delator
- **51 conservados**: sin cartelera pero con apodo propio verosímil. No se
  borran porque faltan por revisar WOW 1-15 y WOW 23, y un peleador que solo
  compitiera ahí saldría como falso siendo real.

**Eliminados (24):** Alex Carpio, Jocinei Alencar, Nauzet Trujillo, David
Gerena, Elguja Kirtadze, Francesco Caruso, Juan José Naranjo, Antonio Espinosa,
Artur Pereira, Dylan Blanco, Inilson Cruz, Aldri Martinez, Christian Justo,
Cristian Valdevinos, Osman Santana, Raul Tutoras, Samba Sarr, Samir Jayba,
Zurab Ivaniadze, Artur Hrynchak, Cristian Jiménez, Javier Pereira,
Levi Brockeen, Rafael Quirama.

**Rescatados de la lista de sospechosos al aparecer en cartelera:**
`Theo Pino` (WOW 21), `Blas Agea` (WOW 16), `Cristian Joita` (WOW 17),
`Alex Sabino` (WOW 17), `Tato Primera` (WOW 16), `Max Kruger` (WOW 21),
`Ander Otaduy` (WOW 22), `Henry Escalante` (WOW 18).
**Ocho peleadores reales que se habrían borrado con una muestra más pequeña.**

WOW queda en **185 peleadores**, 8 divisiones, un campeón por división.

### Purga por apodo duplicado (sesión 5, segunda pasada)

WOW 1-15 y WOW 23 **no son recuperables**: la web oficial solo conserva desde
la 16 (404 en las anteriores), Tapology da 402, Sherdog y MMAtown 403, y el
anexo de Wikipedia solo trae fechas. WOW 23 además no existe: la lista oficial
salta de la 22 a la 24.

Señal adicional encontrada: **apodos repetidos dentro de la misma liga**, marca
de generación automática. "The Lion" salía 3 veces, y "El Matador", "El Toro",
"Tornado", "Phoenix", "El Vikingo", "El Carioca", "El Colombiano" y
"The Warrior" dos cada uno. Ninguno de los no confirmados daba resultados en
búsquedas, mientras que los verificados (Siyar Bahadurzada, Pedro Carvalho,
Acoidan Duque) sí.

**15 eliminados** con tres señales acumuladas: sin cartelera + apodo duplicado
+ sin rastro en la web.

⚠️ **Error cometido y corregido en el acto:** el primer script borró *ambos*
peleadores de cada pareja de apodo, incluidos cuatro confirmados en cartelera
(`Davi Santos`, `Geison Santana`, `Artur Kurtaev`, `Kris Moutinho`).
Restaurados desde la copia de seguridad. Al deduplicar por un atributo
compartido hay que conservar siempre al que tiene verificación.

**WOW final: 170 peleadores**, 8 divisiones, un campeón por división.
Nuevo campeón de peso medio: Raúl Domingo (Borja Jurado eliminado).

### Cruce anterior contra 11 carteleras

De los **209** de WOW: **117 confirmados reales** por aparecer en cartelera,
92 sin aparecer. De esos 92, **31 acumulan además el apodo delator** (sin apodo
o apodo = su propio apellido) y son los de mayor probabilidad de ser inventados.

**Hallazgo importante: varios "sospechosos" eran peleadores REALES con el
nombre mal escrito.** Corregidos:

| estaba | es en realidad | visto en |
|---|---|---|
| Moulsim Saidoulaev | **Mouslim Saidoulaiev** | WOW 20, 25 |
| Seyo Camara | **Seydi Camara** | WOW 19, 25 |
| Isai Villamar | **Isai Villamur** | WOW 19, 25 |
| Fer Martín | **Fernando Martín** | WOW 26 |
| Javi Perez | **Javier Perez** | WOW 19 |
| Craig Mograttan | **Craig McGrattan** | WOW 25 |

**Fantasma eliminado:** `Hecher Badakhshi`, que resultó ser una mezcla de dos
peleadores reales distintos — `Abdul Karim Badakhshi` (WOW 28) y `Hecher Sosa`
(WOW 20).

### Cruce anterior (WOW 27-31)
Reunidos los **65 peleadores** que compitieron en WOW 27, 28, 29, 30 y 31.

- ✅ **Los 65 están en la base.** Ninguno falta: la cobertura de WOW es buena.
- **140 de la base no aparecen** en esas cinco carteleras. **NO se han borrado**:
  cinco veladas no cubren el roster de una promotora, y el propio campeón pluma
  Nikolay Grozdev tampoco aparece (defendió en WOW 25). Ausencia ≠ inactivo.

Sí se han corregido los casos con prueba:
- **Campeones retirados sustituidos.** `Siyar Bahadurzada` (compitió 2001-2020)
  y `Brett Johns` (hasta 2025) figuraban como campeones wélter y gallo de WOW.
  Ahora son **André Fialho** y **Muhammad Mokaev**, ambos en activo.
- `Abdul Karim Badakhshi`, marcado como sospechoso en la sesión 1, **es real**:
  disputó el título de peso mosca a Fabià Sintes en WOW 28. Confirmado que
  hicimos bien en no borrarlo.
- `Acoidan Duque` (#1 ligero de WOW) aparece en el roster de PFL con 22-5, que
  es el récord que ya tiene la base. **Posible cambio de promotora, pendiente.**

---

## ✅ Récords de KSW y Oktagon (sesión 8)

Encontradas dos listas más de Wikipedia con récords:
- [List of current KSW fighters](https://en.wikipedia.org/wiki/List_of_current_Konfrontacja_Sztuk_Walki_fighters)
  → **49 récords corregidos**
- [List of current Oktagon MMA fighters](https://en.wikipedia.org/wiki/List_of_current_Oktagon_MMA_fighters)
  → **35 récords corregidos** + campeones verificados Will Fleury (pesado) y
  Mochamed Machaev (pluma)

**PFL no tiene lista con récords utilizable**: sus secciones de Wikipedia son
altas, bajas, rankings y suspensiones, y la tabla de roster viene sin la
columna de récord. Sigue pendiente.

### Fuentes en bloque encontradas hasta ahora
| promotora | página | récords |
|---|---|---|
| UFC | List of current UFC fighters | ✅ 270 |
| ONE | List of current ONE fighters | ✅ 53 |
| ACA | List of current ACA fighters | ✅ 70 |
| KSW | List of current KSW fighters | ✅ 49 |
| Oktagon | List of current Oktagon MMA fighters | ✅ 35 |
| PFL | existe pero sin columna de récord | ❌ |
| AMC, M-1, Road FC, Shooto, GC, AKO, AFL, WOW | no existen | ❌ |

---

## ESTADO DE VERIFICACIÓN DE RÉCORDS

| liga | verificados | de |
|---|---|---|
| UFA | 270 | 270 ✅ |
| ONE | 53 | 147 |
| WOW | 8 | 205 |
| RIZIN / RISING | solo campeones | 197 |
| PFL y las 11 restantes | 0 | ~1.800 |

---

## ✅ CW, ABYSS, M1 y AMC (sesión 6)

### 🔴 La etiqueta CW contenía el roster de KSW, no de Cage Warriors
Los ocho "campeones de Cage Warriors" eran **campeones de KSW**: Phil De Fries,
Paweł Pawlak, Adrian Bartosiński, Salahdine Parnasse, Damian Janikowski,
Marcin Wrzesień, Jakub Wikłacz e Ibragim Chuzhigaev. Verificado contra los
resultados de KSW 114 y KSW 117 de 2026. El roster entero era polaco, con
Mamed Khalidov incluido.

`league.dart` usa `CW` = Cage Warriors (Reino Unido) y `KOC` = KSW (Polonia).
- **171 peleadores reubicados de CW a KOC.** Sin solapamiento con los 75 que
  ya había, así que la fusión fue limpia. KSW queda en 244.
- **Cage Warriors reconstruida con 22 peleadores reales**, con sus siete
  campeones de 2026 verificados: James Webb (semipesado), Paddy McCorry
  (medio), Justin Burlinson (wélter), Ieuan Davies (ligero), Nik Bagley
  (pluma), Weslley Maia (gallo) y Nicolas Leblond (mosca). Más aspirantes del
  circuito: Dario Bellandi, Solomon Simon, Omiel Brown, Aiden Lee, Leon Hill,
  Nathan Fletcher, George Staines y compañía.

### Purga de fantasmas: 58 eliminados
Criterio combinado: **apodo igual a su propio apellido Y ese apellido repetido
en la misma liga**. Es la firma inequívoca de generación automática.

M1 era el caso extremo: `Smirnov` aparecía **seis veces**, `Novikov` cinco,
`Ivanov` y `Morozov` cuatro, todos con el apellido de apodo.

| liga | eliminados |
|---|---|
| M1 | 45 |
| ABYSS | 6 |
| AMC | 5 |
| KSW | 2 |

Se conserva siempre al mejor situado de cada grupo, por si el apellido
corresponde a alguien real.

### Estado tras la sesión
**2.563 peleadores**, 0 divisiones con dos campeones, verificado **por liga**
(no por etiqueta) en las 17 promotoras con sus alias.

---

## ✅ ACA, DEEP, DWCS y verificación global (sesión 7)

### 🔴 Segunda liga mal etiquetada: ABYSS contenía el roster de ACA
Mismo patrón que CW/KSW. La etiqueta `ABYSS` (= DEEP, Japón en `league.dart`)
tenía un roster **entero ruso y daguestaní**, y la etiqueta `ACA` estaba
**vacía**. Confirmado: **Islam Omarov** y **Magomedrasul Gasanov**, campeones
de la base, son los campeones reales de ACA en 2026.

- **205 peleadores reetiquetados de ABYSS a ACA.**
- **70 récords corregidos** con
  [List of current ACA fighters](https://en.wikipedia.org/wiki/List_of_current_Absolute_Championship_Akhmat_fighters).
- Campeón de peso mosca corregido: era Anatoliy Kondratiev, es **Azamat Pshukov**.
- **DEEP reconstruida** con peleadores japoneses reales, entre ellos sus
  campeones verificados Jin Aoi (pluma) y Shunta Nomura (ligero).

### DWCS no reparte títulos
Tenía 8 campeones. Es una serie de contendientes de UFC, no una promotora con
cinturones. Eliminados.

### ⚠️ Error repetido por tercera vez
Al añadir peleadores a DEEP volví a crear duplicados de gente que ya estaba en
RIZIN (Juri Ohara, Shunta Nomura, Yutaka Saito, Satoshi Yamasu, Kenta
Takizawa, Kota Miura). El deduplicador los resolvió pero DEEP se quedó en 4.

**REGLA: antes de añadir CUALQUIER peleador, buscarlo por nombre normalizado
en TODA la base.** Me ha pasado en UFA, en DEEP y casi en WOW.

### Estado final verificado
- **2.567 peleadores**
- **0 nombres repetidos** en toda la base
- **0 divisiones con dos campeones**, comprobado por LIGA con sus alias

| liga | peleadores | | liga | peleadores |
|---|---|---|---|---|
| UFA | 267 | | FIRST (ONE) | 147 |
| AFL | 267 | | GFN (AMC) | 147 |
| PFL | 253 | | HEX (Oktagon) | 116 |
| KOC (KSW) | 244 | | N1 (M-1) | 100 |
| ACA | 205 | | SHO | 74 |
| SFC (Road FC) | 202 | | GC | 63 |
| RISING (Rizin) | 193 | | DWCS | 60 |
| WOW | 170 | | AKO | 33 |
| | | | CW | 22 |
| | | | ABYSS (DEEP) | 4 |

---

## ✅ Ampliación de DEEP, Cage Warriors y WOW (sesión 8)

**+53 peleadores reales**, aplicando por fin la regla que se había incumplido
tres veces: el script comprueba cada nombre **normalizado contra toda la base**
antes de insertar. Saltó 12 que ya existían (Sam Creasey, Rhys McKee,
Naoki Inoue, Levan Kirtadze…), que es justo lo que antes generaba duplicados.

| liga | antes | ahora |
|---|---|---|
| DEEP | 4 | **14** |
| Cage Warriors | 22 | **34** |
| WOW | 170 | **201** |

Los de WOW salen todos de las carteleras reales de WOW 16 a 31: Alessandro
Ortolani, Pepe Cavada, Cherif Larossi, Manuel Lancioli, Richard Proaño,
Kevin Valderas, Adriano Camillo, Patrick Lehane, Thiago Henrique, Nacho Campos,
Bernardo Passos, Yunus Emre Batan y compañía.

### Tests estadísticos flaky corregidos
Dos tests fallaban de forma intermitente por umbrales demasiado ajustados. Se
midieron los valores reales antes de fijarlos:
- **Rondas 10-8 con diferencia de nivel (80 vs 62):** 19-22% real. El umbral
  estaba en 22 y ahora es 32. Sigue detectando la regresión del contador
  acumulado, que disparaba ese ratio mucho más arriba.
- **Efecto del fisioterapeuta:** con fatiga 40 la diferencia era de solo 1,2
  puntos (6,4% frente a 5,1%) y se perdía en el ruido. Se mide con fatiga 70,
  donde es de 2,7 puntos (9,9% frente a 7,2%), y se exige margen explícito.

Verificado con **6 ejecuciones limpias seguidas** de la suite completa.

### Estado final: 2.620 peleadores
0 nombres repetidos · 0 divisiones con dos campeones (verificado por liga)

---

## ✅ Ligas menores — purga final (sesión 9)

### Road FC era casi todo relleno generado
28 apodos compartidos sobre 202 peleadores, con **plantillas repetidas**:
"The Hawk" ×11, "The Storm" ×10, "The Warrior" ×10, "The Ace" ×10,
"The Dragon" ×9, "The Ghost" ×8, "The Rookie" ×8, "The Prospect" ×8.

Los campeones **sí son reales** y se salvan por tener apodo propio: Kwon Won-il
"The Pride of Korea", Kim Dong-hyun "Stun Gun", Park Jun-yong (que además está
en el roster de UFC), Kang Kyung-ho.

**139 eliminados.** Road FC queda en 63.

### AFL: otro patrón y un bug de puestos
AFL no usaba apodos plantilla sino que **107 peleadores no tenían apodo**.
Purga moderada: solo los que además estaban fuera del top-15 visible, con un
suelo de 120 para no dejar sin rivales la liga de entrada. **76 eliminados**,
quedan 186.

Además **AFL tenía puestos repetidos** (#5 dos veces, #11 dos veces) porque se
excluía de las renumeraciones al no repartir título. Renumerada desde #1.

### DWCS igual
Al quitarle los 8 campeones inventados quedaron 8 divisiones con dos #1.
Renumerada también desde #1.

### Criterio aplicado
Apodo plantilla (compartido por 3+) o apellido repetido con apodo = apellido.
**Se respetan siempre campeón y top-3**, que sostienen la estructura de la liga
y suelen ser los peleadores reales. Y nunca se baja de un mínimo por liga.

| liga | tenía | quedan |
|---|---|---|
| Road FC | 202 | 63 |
| AFL | 267 | 186 |
| M-1 | 100 | 94 |
| AMC | 147 | 145 |
| Shooto | 74 | 73 |

---

## ✅ AUDITORÍA COMPLETADA — estado final

**2.391 peleadores** (eran 2.674). **283 eliminados** entre fantasmas,
duplicados y relleno generado; **~90 añadidos** reales.

- **0 nombres repetidos** en toda la base
- **0 divisiones con dos campeones** (verificado por LIGA, con alias)
- **0 divisiones con puestos repetidos**
- **477 récords corregidos** contra fuente oficial

Las 17 promotoras revisadas. Dos ligas estaban **enteras en la etiqueta
equivocada** (CW tenía KSW, ABYSS tenía ACA) y se reubicaron.

---

## ✅ Auditoría exhaustiva final (sesión 10)

Script de verificación con **7 criterios** ejecutado sobre toda la base:
nombres repetidos, nombres casi idénticos por liga, apodos plantilla, puestos
repetidos, campeones por división, divisiones sin campeón y campeones con
récord inverosímil.

### Destapó 15 duplicados que se habían escapado
Todos eran **la misma persona con grafía distinta**, y se colaron porque las
comprobaciones anteriores comparaban texto exacto:

| conservado | eliminado | causa |
|---|---|---|
| Borys Mańkowski | Borys Mankowski | diacríticos |
| Cezary Kęsik | Cezary Kesik | diacríticos |
| Roman Szymanski | Roman Szymański | diacríticos |
| Daniel Tărchilă | Daniel Tarchila | diacríticos |
| Zdenek Polivka | Zdeněk Polívka | diacríticos |
| Roberto de Souza | Roberto De Souza | mayúscula |
| Jonathan García | Jonathan Garcia | diacríticos |
| Robert Ruchała | Robert Ruchala | **ł polaca: no la descompone NFKD** |
| Selim Topuz | Selim Topuz Jr | sufijo Jr |
| Sergey Klyuev | Sergey Klyuev Jr | sufijo Jr |
| Miguel Baeza Jr | Miguel Baeza | sufijo Jr |
| Igor Litvinov | Igor Litvin | variante |
| Na Hyun-woo | Nam Hyun-woo | variante |
| Alberto Morales | Albert Morales | variante |
| Jonathan García | Jonatan Garcia | variante |

**Lección técnica:** `unicodedata.NFKD` **no descompone la ł polaca ni la đ**.
Hay que traducirlas a mano antes de normalizar, o los duplicados polacos y
croatas pasan desapercibidos.

También corregido: **Alejandro Ríos** era campeón de peso medio de Combate
Global con récord **3-0**. Sustituido por Marcello Rojo (15-7).

### Estado final: 2.376 peleadores
| criterio | resultado |
|---|---|
| nombres exactamente repetidos | **0** |
| nombres casi idénticos por liga | **0** |
| divisiones con puesto repetido | **0** |
| divisiones con más de un campeón | **0** |
| divisiones pobladas sin campeón | **0** |
| campeones con récord inverosímil | **0** |

### ⚠️ Lo único que queda: 33 apodos compartidos
UFA 3 ("The Great" ×3), RISING 6, KOC 18 ("The Giant" ×4), SFC 3, GC 3.
**No se han tocado**: tres o cuatro peleadores compartiendo un apodo común es
perfectamente normal entre peleadores reales — en UFC hay varios "The Great".
El criterio de purga solo se aplicó donde había 8-11 repeticiones, que sí es
firma de generación automática.

---

## ✅ Auditoría de COHERENCIA (sesión 11)

Segunda batería de criterios, esta vez sobre la lógica interna de los datos y
no sobre duplicados. Detectó y se corrigió:

### 1. Finalizaciones imposibles (4)
Peleadores con más KOs y sumisiones que victorias totales:
`Lone'er Kavanagh` 10V con 13KO+1SUB · `Vladimir Lengál` 9V con 11KO ·
`Paul Craig` 16V con 5KO+12SUB · `Levi Batchelor` 3V con 1KO+3SUB.
Repartidos proporcionalmente hasta cuadrar con las victorias.

### 2. Peleadores con récord 0-0 (16)
Todos de WOW y todos **reales**, confirmados en cartelera (Diego Esteche,
Blas Agea, Cristian Joita, Max Kruger…). Era un hueco de datos, no gente
inventada. Además rompía el cálculo de `koInstinct`, que divide por victorias.
Asignado récord modesto de regional en activo según su nivel.

### 3. Leyendas retiradas ocupando el ranking (7)
`Kazushi Sakuraba` (55 años) era **#3** de Rizin, `Tsuyoshi Kohsaka` (50) #2,
`Minowaman` (48) **#1**, `Fedor Emelianenko` (48) #15 de M-1, `Jeff Monson`
(52) #14. Sacados del ranking visible; siguen en el roster como veteranos.

`Aleksei Oleinik` (47) se mantiene como campeón de AMC: sigue compitiendo.

### ⚠️ Detectado y NO corregido, por criterio
- **4 campeones de WOW con media inferior a su #1.** Es correcto: Fabià
  Sintes, Grozdev e Ibragimov son los campeones **reales** verificados, y en el
  MMA real el campeón no siempre es el mejor valorado. El problema de fondo es
  que algunos aspirantes de WOW sin verificar tienen stats infladas (80 de
  media en una promotora regional).
- **6 peleadores con media 80+ en ligas menores.** Casi todos legítimos:
  Muhammad Mokaev peleó en WOW 31, Siyar Bahadurzada y Roger Huerta son
  veteranos de UFC en promotoras pequeñas. Es realista.
- **33 apodos compartidos** (3-4 por liga). Normal entre peleadores reales.

---

## ✅ Escalera de nivel entre ligas (sesión 12)

Auditoría del **nivel medio por liga contra su prestigio**. Estaba descuadrada:
Shooto tenía media 74 con prestigio 28, Combate Global 71 con prestigio 18 y
AKO 72 con prestigio 15 — al nivel de ligas europeas de tier medio. Y al revés,
las dos ligas reconstruidas a mano (Cage Warriors y DEEP) se quedaron cortas.

Se aplicó un **desplazamiento** por liga, no un escalado: conserva intacto el
orden relativo, así que los campeones siguen siendo los mejores de su división.
**1.254 peleadores ajustados.**

### Escalera resultante
`AFL 62 → WOW 66 → GC 67 → AKO 68 → DEEP 69 → Shooto 70 → Road FC 71 →
Oktagon 72 → CW 75 → AMC 75 → M-1 76 → KSW 77 → ACA 79 → Rizin 81 →
DWCS 81 → ONE 82 → PFL 83 → UFC 86`

El jugador arranca con ~63 de media, así que AFL y WOW quedan a su alcance y
cada liga es un peldaño legible. De paso desaparecieron las 6 incidencias de
"media 80+ en liga de prestigio bajo".

## ✅ Ampliación de ligas finas

**AKO solo tenía DOS divisiones** (pluma y ligero): un peleador de cualquier
otro peso no podía competir ahí jamás. DEEP tenía divisiones con un solo
peleador, que se convertía en campeón por defecto sin nadie contra quien pelear.

| liga | antes | ahora | divisiones |
|---|---|---|---|
| DEEP | 14 | **29** | 8 |
| Cage Warriors | 34 | **43** | 8 |
| AKO | 33 | **45** | 2 → **8** |

El filtro de duplicados saltó 6 que ya existían (Ryuta Sakurai, Masanori
Kanehara, Ciaran Clarke, Lewis Long…), confirmando que la regla funciona.

**Total: 2.412 peleadores.**

---

## ✅ Tercera batería de coherencia (sesión 13)

### 🔴 Bug en mi propio renumerado: las leyendas volvían al ranking
Se desranquearon los veteranos de 48+ en la sesión 11, pero **el renumerado
posterior los devolvía al top**: ordena por calidad (récord + stats) sin mirar
la edad, y Fedor Emelianenko con 40-7 volvía al #3. Sakuraba, con **55 años**,
reaparecía como #7 de Rizin.

Corregido en dos capas:
1. **Penalización por edad** en la fórmula de calidad: −9 por año a partir de 38.
2. **Regla dura**: a partir de **46 años nadie ocupa puesto** en el ranking
   visible. Siguen en el roster como veteranos y el motor puede emparejarlos.

Rankeados de 46+: **0**. De 43+: 8 (todos por debajo del #10).

### Edades imposibles para su récord (9)
`Szymon Bajor` figuraba con **24 años y 39 peleas**, `David Kozma` con 29 y 48.
Como el récord venía verificado de Wikipedia, lo que estaba mal era la edad.
Ajustadas al mínimo plausible (debut a los 18, máximo ~4 combates al año).

### Divisiones con menos de 4 peleadores (8 → 0)
AKO tenía **solo dos divisiones** y las seis que creé quedaron con 2 peleadores
cada una; DEEP tenía divisiones con 2. Rellenadas: ninguna división del juego
baja de 4.

### Verificación que salió limpia
La relación **potencia/cardio por categoría es correcta**: la potencia sube de
72,0 en peso mosca a 80,5 en pesado y el cardio baja de 76,6 a 75,5. No hizo
falta tocar nada.

### Test intermitente eliminado
`el fisioterapeuta reduce las lesiones` fallaba ~1 de cada 4 ejecuciones. La
diferencia real es de 2,7 puntos y con 3.000 muestras el error de muestreo se
comía el margen. Ahora usa **9.000 muestras con fatiga 85** y margen de 1,0.
Verificado con **6 ejecuciones limpias seguidas**.

---

## 🔴 PROGRESIÓN ENTRE PROMOTORAS — el fallo de fondo (sesión 14)

Al normalizar el nivel de las ligas quedó al descubierto algo que llevaba ahí
desde el principio: **los requisitos de entrada de `_playerFitsLeague` estaban
calibrados contra una escala de stats que ya no existía.**

Medido: un jugador que cumplía justo el umbral entraba a una liga cuyos rivales
estaban **8-19 puntos por encima**, y ganaba entre el **1% y el 20**%.

| liga | exigía | rival de debut | victorias |
|---|---|---|---|
| WOW | 46 | 61 | **2%** |
| AKO | 46 | 65 | **3%** |
| ACA | 63 | 79 | **4%** |
| PFL | 68 | 81 | **5%** |
| UFA | **73** | **85** | **7%** |

**No era el motor de pelea: las ligas te fichaban mucho antes de que
estuvieras listo.** Eso explica la sensación de perder siempre incluso después
de arreglar el emparejamiento de AFL.

### Umbrales recalibrados al nivel real
| prestigio | antes | ahora | liga |
|---|---|---|---|
| ≥95 | 73 | **80** | UFA |
| ≥80 | 68 | **76** | PFL/ONE/DWCS/Rizin |
| ≥72 | 63 | **75** | ACA (roster muy denso) |
| ≥65 | 63 | **71** | KSW |
| ≥48 | 58 | **63** | Oktagon/CW/M-1 |
| ≥25 | 52 | **58** | Shooto/DEEP/Road FC |
| ≥10 | 46 | **56** | WOW/AKO/GC |
| resto | 40 | 40 | AFL (entrada) |

### Resultado medido
Entrando con el **mínimo exigido**: entre 17% y 41% de victorias. Entrando
**4 puntos por encima**, que es lo normal si se entrena: entre **29% y 68%**.
Eres aspirante, no víctima, y la distancia se cierra entrenando.

### El test cazó un fallo mío
`test/league_progression_test.dart` detectó que **Shooto (prestigio 28) exigía
menos que WOW (prestigio 12)**: una liga más prestigiosa pedía menos nivel.
Corregido a 58. El test vigila que los umbrales sean monótonos y que ningún
salto entre escalones supere los 16 puntos, para que el jugador nunca se quede
atascado sin liga a la que subir.

---

## Pendientes, en orden de la próxima sesión

1. **UFA (UFC)** — 264 peleadores, 8 campeones. La más importante.
2. **PFL** — 255
3. **ONE** — 148
4. **RIZIN / RISING** — 141 + 57 (¿duplicadas entre sí?)
5. **CW (Cage Warriors)** — 176
6. **ABYSS (DEEP)** — 214, con 146 apodos sospechosos
7. **M1** — 145, con 108 sospechosos
8. **AMC** — 156, 18 pares casi idénticos
9. **AFL** — 268, sin campeones (correcto: no reparte título)
10. **SFC, OKT, SHO, KOC, GC, DWCS, AKO** — las menores

### Nota técnica
Tapology devuelve **HTTP 402** a la descarga automática. Sirven en su lugar:
web oficial de cada promotora, Wikipedia, Sherdog (403 a veces), mma.es,
spaceboxing y las notas de prensa de cada evento.

## Motor de pelea — realismo estadístico (sesión final)

Objetivo: "que sea realista y con número de golpes realistas". Se midió el perfil
completo contra medias reales de UFC y se ajustó iterativamente hasta que todas
las magnitudes cayeran dentro del rango real.

### Perfil final medido (1.500 peleas parejas 72 vs 72, táctica equilibrada)

| Magnitud (por peleador, 3 asaltos) | Motor | Real UFC |
|---|---|---|
| Golpes totales conectados | 78,3 | 70-95 |
| Golpes significativos | 44,7 | 45-55 |
| Derribos conseguidos | 0,97 | ~1,3 |
| Intentos de sumisión | 0,59 | ~0,6 |
| Knockdowns | 0,21 | ~0,25 |
| Empates | 1,3% | ~1% |
| Rondas 10-8 | <7% | 4-5% |

### Reparto de resultados por escenario (400 peleas cada uno)

| Escenario | KO/TKO | SUB | Decisión |
|---|---|---|---|
| Dos malos (55) | 11% | 22% | 67% |
| Dos medios (70) | 13% | 21% | 67% |
| Dos élite (90) | 13% | 19% | 69% |
| Pegador vs barbilla frágil | 21% | 22% | 57% |
| Los dos buscando el KO | 32% | 27% | 42% |
| Los dos a distancia | 3% | 12% | 86% |

La táctica es el factor dominante: buscar el KO da un 59% de finalizaciones y
pelear a distancia un 15%. Entre peleadores idénticos y con táctica neutra sale
un 33%; el ~50% real del MMA incluye emparejamientos desiguales y estilos
agresivos, que aquí también lo alcanzan.

### El bug estructural que bloqueaba el ajuste

Subir la frecuencia de derribos hundía a la vez el volumen de golpes Y los KO,
así que grappling y striking parecían irreconciliables. La causa: en
`_executeTakedown`, la rama del sprawl (derribo defendido con claridad) devolvía
solo texto. Cada intento fallido borraba un minuto entero de pelea. Con la
urgencia de derribo al 32%, eso eran ~5 minutos muertos por combate.

Arreglado encadenando el sprawl a `_executeStriking` — en el MMA real la pelea
vuelve al centro y se sigue golpeando. Con eso, la urgencia de derribo subió de
24 a 32 (y de 50 a 60 con ventaja de grappling) sin coste en golpeo, y los
intentos de sumisión pasaron de 0,38 a 0,59, ya en el valor real.

### Ajustes aplicados en `lib/fight_engine.dart`

- `takedownUrgency` 24/36/50 → 32/45/60
- `subUrgency` 34/55 → 42/62
- `kdChance`: coeficiente 1,70 → 3,95 (los KO habían caído al 5% al subir el grappling)
- Golpes significativos en suelo 7-11 → 9-13; en clinch 6 → 8
- `numStrikes` de pie 9-17 → 10-19
- Umbral de dominio para 10-8: 95 → 110; derribo + dominio: >32 y 35% → >45 y 22%

## Limpieza final de la base y fin de carrera

### Barrido de integridad (2.428 → 2.425 peleadores)

Pasada automática sobre toda la base buscando regresiones de tantas ediciones:

- **Duplicados por nombre normalizado**: 3, todos entre promotoras distintas.
  Verificados uno a uno antes de tocar nada.
  - *Samuel Krištofič*: el real compite en **Oktagon** (17-8, excampeón interino
    de peso medio). La copia en KSW era falsa → borrada.
  - *Przemysław Mysiala*: veterano de **KSW** (24-12, 11 KO y 12 sumisiones).
    La copia en Oktagon era falsa → borrada.
  - *André Fialho*: la ficha de DWCS estaba inventada (apodo "Touros",
    récord 16-4) → borrada. La de WOW corregida a su récord real **17-10** y
    32 años; hoy compite en Ares FC, que no está en el juego.
- **Rankings**: 0 divisiones incoherentes de 145. Ningún rango duplicado,
  ningún campeón doble.
- **Récords**: 0 imposibles (finalizaciones > victorias), 0 negativos, 0 fichas
  sin peleas.
- Los huecos de numeración que dejan los borrados no se ven en el juego:
  `_normalizeRoster` renumera el escalafón en runtime.

### Sistema de fin de carrera (nuevo)

La carrera **no terminaba nunca**. `applyAgeDecline` restaba cardio, barbilla,
potencia y pegada cada seis meses a partir de los 35 y `age++` corría cada año,
pero nada cerraba la partida: el peleador podía llegar a los 60 con las stats
en el suelo y el juego seguía ofreciéndole peleas.

**Retirada forzada** (`Manager.forcedRetirementReason`), pensada para que no
sea un corte por edad a secas — un veterano sano sigue compitiendo, como en la
realidad:

| Condición | Motivo |
|---|---|
| 43 años | La comisión no renueva la licencia |
| 38+ y `maxChin` ≤ 60 | Demasiado daño acumulado |
| 36+ y 4 derrotas seguidas | Ninguna promotora te firma |
| 40+ y desgaste ≥ 30 | El cuerpo ya no responde |

**Retirada voluntaria**: botón "COLGAR LOS GUANTES" al pie del PERFIL, con
confirmación. Encima aparece `retirementWarning` cuando el final se acerca
(41 años, barbilla ≤ 70 pasados los 37, tres derrotas seguidas pasados los 35).

**Pantalla de legado** (`lib/retirement_screen.dart`): récord, finalizaciones,
títulos y defensas, la victoria que te definió, ligas donde peleaste, puntos de
legado y un veredicto de una línea. Recibe un `CareerSummary` inmutable, no el
Manager. Desde ahí se empieza una carrera nueva o se vuelve al menú.

**Dos bugs encontrados al escribir los tests:**

1. `advanceWeek()` seguía corriendo tras la retirada: cobraba gimnasio, coste
   de vida y patrocinios de un peleador que ya no competía. Arreglado con una
   guarda al principio de la función. El primer test no lo detectó porque
   avanzaba 30 semanas — exactamente 2 meses de 15, así que `week` daba la
   vuelta y parecía intacta. Ahora avanza 37 y comprueba semana, mes, edad y
   dinero.
2. **El legado estaba mal calibrado**: medía volumen de peleas, no lo que define
   una carrera. Un doble campeón con 5 defensas y récord 27-3 sacaba 255 puntos
   → 'CONTENDIENTE', el mismo escalón que un veterano sin cinturones, y
   'LEYENDA' con 500 era prácticamente inalcanzable. Los títulos pasan de 25 a
   40 puntos y las defensas de 15 a 25; escalones bajados a 320 / 200 / 100 / 40.

63 tests en verde (+15: 12 de lógica de retirada y 3 de render de la pantalla,
incluida una pantalla estrecha de 320 px). `flutter analyze` en 185 issues y
0 errores.

## Eventos entre días: catálogo nuevo y consecuencias visibles

*(Este catálogo se quitó entero en noviembre de 2026: ver «Eventos entre semana, rehechos de
cero», al final. El enfriamiento, los momentos y la tarjeta del resultado siguen igual.)*

Petición: "añade muchos más eventos que aparecen entre días y además que las
decisiones tengan consecuencias porque hay algunos que les das y no lo hace".

### Por qué parecía que los botones no hacían nada

Tres causas distintas, todas reales:

1. **El jugador no veía nada.** La UI hacía `ev.onOptionA(manager)` y un
   `setState`. Los handlers no devolvían nada, así que si el efecto era
   "+2 disciplina" no había forma de saber que había pasado algo.
2. **Media docena de opciones no hacían nada de verdad.** Su handler era
   literalmente `(m) { m.pendingEvent = null; }`.
3. **Las opciones de pago fallaban en silencio.** El patrón era
   `if (m.money >= 3000) { ...efecto... }` **sin rama else**. Sin fondos: el
   evento se cerraba, el dinero seguía igual y no aparecía ningún aviso.

Había un cuarto problema más sutil: **la moral empieza en 100**, así que todo
premio de "+moral" era un no-op al principio de la partida.

### Qué se ha hecho

El `switch` de 33 casos dentro de `manager.dart` se ha sustituido por
`lib/random_events.dart`, un catálogo de **83 eventos**.

- Los handlers pasan de `Function(Manager)` a **`String Function(Manager)`**:
  el compilador obliga a que toda rama diga qué ha hecho.
- Los efectos se aplican con un `_Efecto` encadenable que **muta y narra a la
  vez** (`_e(m).dinero(-3000).lucha(2).iq(3).texto`), así que el texto que se
  enseña no puede desviarse de lo que se ha aplicado.
- Los eventos de pago usan `_sinFondos`, que avisa con claridad y aplica una
  consecuencia real (frustración) en vez de tragarse la elección.
- `Manager.resolveEvent(optionA:)` limpia `pendingEvent` **antes** de ejecutar
  el handler: hay eventos que avanzan el calendario, y avanzar puede generar
  otro evento que antes se borraba nada más nacer.
- La UI abre un diálogo con el resultado. Cuando la tarjeta va en popup, el
  resultado se encola y se muestra al cerrarse: el popup se autocierra al
  detectar el evento resuelto y se habría llevado por delante el diálogo.
- **Eventos contextuales**: los builders devuelven null cuando no encajan, así
  que el homenaje de la ciudad solo sale si has sido campeón, la crisis de
  confianza solo con derrotas encadenadas, la tentación del coche de lujo solo
  con dinero en la cuenta y el préstamo turbio solo estando sin blanca.
- **Frecuencia de 3% a 10% por avance**: al 3% salía menos de uno cada dos
  meses y con 83 eventos la mayoría no se veían nunca. Al 10% sale ~1,5 al mes.

### El test que impide que vuelva a pasar

`test/random_events_test.dart` recorre el catálogo entero y exige, para **cada
opción de cada evento**, con seis semillas distintas y con la cartera llena y
vacía, que devuelva un texto y que **cambie de verdad algo del estado**
(dinero, fatiga, lesión, reputación, moral, las 9 stats, seguidores,
satisfacción de la promotora o el feed).

Ese test cazó tres opciones muertas recién escritas por mí — "Especialista en
Defensa de Derribo", "Nutricionista Nuevo" y "Curso de Reglas y Arbitraje" —
las tres por apoyarse solo en `+moral` con la moral ya al tope. Corregidas.

71 tests en verde. `flutter analyze` baja de 185 a **178 issues**, 0 errores.

## Más decisiones, más patrocinios, y avanzar días sin peaje

Petición: más patrocinios y más decisiones del tipo "someter al borracho en el
pub", para que el juego avance más despacio **sin** que avanzar los días se
haga pesado. Y que todas las decisiones se presenten igual, salvo tres.

### El contenido

- **Decisiones: de 33 a 128.** Segunda tanda con situaciones concretas donde lo
  que eliges se nota: un robo en el metro, un compañero que se dopa, quedarte
  el hueco en el cartel de un lesionado, apostar por ti mismo, una infiltración
  para llegar al sábado, un youtuber que quiere subirse a la jaula, cubrir la
  mentira de un compañero, la universidad o la jaula.
- **Patrocinadores: de ~50 a 120.** Repartidos por los cinco escalones. Antes,
  pasando de reputación media te quedabas sin ofertas nuevas y los tres huecos
  se llenaban siempre con las mismas marcas.

### Cómo se evita que avanzar sea un peaje

La vía fácil para "que pasen más cosas" —subir la frecuencia de los popups—
convierte avanzar días en cerrar ventanas. Así que hay **dos niveles**:

| | Frecuencia | Interrumpe |
|---|---|---|
| **Eventos** (elige A o B) | ~14% por avance, con enfriamiento de 4 | Sí, popup |
| **Momentos** (45 en total) | ~45% por avance | No: una línea |

Los momentos se aplican solos y se leen de un vistazo en el bloque **ESTOS
DÍAS** del Dashboard. Sus efectos son pequeños a propósito (±1 punto, algo de
fatiga, calderilla), pero acumulados hacen que las semanas entre peleas pesen:
el cuerpo se carga y hay que gestionarlo. Ese es el freno al ritmo, no más
clics.

Un test comprueba sobre 400 avances que **nunca salen dos popups seguidos**.
Ese test encontró un agujero real: el enfriamiento solo lo aplicaba el
generador aleatorio, así que una oferta de patrocinio o del torneo KOTS podía
caer justo detrás de un evento. Se ha movido al **setter de `pendingEvent`**,
de modo que cualquier fuente lo reinicia.

### Una sola forma para las decisiones

Todo lo que sea "elige A o B" pasa ahora por `_decisionCard`. Antes cada sitio
se dibujaba su propia interfaz: la retirada usaba un `AlertDialog` gris que no
se parecía en nada al resto. También el rescate de deuda usa la misma tarjeta
(con una sola opción, porque ahí no hay nada que elegir).

**Las tres excepciones acordadas siguen intactas e inline en el Dashboard**:
ofertas de combate, ofertas de representante y la tarjeta opcional de ver un
vídeo cuando el saldo está bajo. Los menús de construir gimnasio, contratar
entrenador e instalar equipamiento no se han tocado: son formularios, no
decisiones.

74 tests en verde. `flutter analyze` en **177 issues**, 0 errores.

## Jueces realistas y tarjetas al estilo nuevo

### El criterio de puntuación era puro volumen

La fórmula del asalto era `sig*2,0 + daño*0,35 + control*0,25`. Tres problemas:

- **El daño pesaba seis veces menos que los golpes contados.** Quien repartía
  cien toques flojos le ganaba a quien hacía daño de verdad.
- **Los derribos no puntuaban.** Solo entraban de refilón por el control.
- **La presión no existía.** Se podía dictar el ritmo los cinco minutos sin que
  eso valiera nada en la tarjeta.

Ahora sigue el orden real de las Reglas Unificadas — golpeo efectivo (daño
primero, volumen después), agresividad efectiva, control de la zona:

```dart
roundDamage * 0.55 + roundSig * 1.55 + roundTd * 7.0
    + roundControl * 0.30 + roundPressure * 0.9
```

`roundPressure` cuenta los minutos en los que cada uno llevó la iniciativa, que
es la agresividad efectiva que un juez ve. `roundTd` son los derribos **de esa
ronda** (antes ni se separaban de los de toda la pelea).

### Medido, con 700 peleas

| | Antes | Ahora | Real UFC |
|---|---|---|---|
| Gana quien conecta más significativos | 85% | **86%** | ~86% |
| Robos de verdad (pierde con +25% de sig, sin derribos ni derribos-KO que lo justifiquen) | 6,7% | **1,5%** | ~3% |
| Derribos del ganador vs del perdedor | 1,46 / 0,75 | 1,49 / 0,72 | — |

El 13% que gana conectando menos lo hace con derribos o derribos-KO: eso es
MMA, no kickboxing. Y las tarjetas escalan con el desnivel — barridos 30-27 o
más: **43%** entre parejos, **62%** con +6 de nivel, **90%** con +14.

El perfil de golpeo se mantiene: 80,4 golpes totales por peleador (real 70-95),
46,1 significativos (real 45-55), 0,94 derribos, 0,22 knockdowns, 0,2% empates.

### Las tarjetas, a un solo chasis

Habían ido creciendo cada una por su lado: la oferta de pelea con radio 16,
borde de 1,5 y un `Divider` bajo el título; las de representante con radio 12 y
banda fina; la de evento con otra cosa. Ahora todas cuelgan de `_panelCard` y
`_decisionCard`, que comparten chasis: banda de cabecera con color de acento,
etiqueta en mayúsculas y cuerpo debajo. Cambiar el aspecto del juego es tocar
esos dos sitios. Las ofertas de la UFC y del Contender Series se tiñen de
dorado para distinguirse de un contrato regional.

### Desbordes de layout: 5 preexistentes, 2 arreglados

El test de render del Dashboard destapó **cinco desbordes horizontales que ya
existían** (medidos antes de tocar nada). Arreglados dos:

- La cabecera: entre las dos rayas decorativas, los dos iconos y el título con
  `letterSpacing 4`, no cabía. Ahora se encoge en bloque con `FittedBox`.
- El panel de dinero: con la fecha larga y el saldo en millones se pasaba.
  Fecha y seguidores van en un bloque flexible.

**Quedan tres, en la ficha del peleador y un botón del cuerpo.** No son de las
tarjetas rediseñadas y no los he tocado. El test los cuenta en vez de exigir
cero, así que si aparece uno nuevo salta.

### Tres tests que parpadeaban, arreglados midiendo

- *Ratio pegador/puntos*: el ratio real va de 2,0 a 3,5 con el límite en 1,5,
  pero con 250 peleas por rama bajaba del límite cada bastantes ejecuciones.
  Subido a 500.
- *Progresión entre promotoras*: 120 peleas dejaban la tasa rozando el mínimo.
  Subido a 300.
- *Economía a 6 meses*: este era culpa mía. Los momentos nuevos gastaban dinero
  (licencia, reconocimiento médico, guantes, multas) y drenaban una partida
  ociosa. Reequilibrados para que el neto ronde cero: siguen dando sabor sin
  mover el balance.

83 tests en verde en 7 pasadas. `flutter analyze` en **177 issues**, 0 errores.

## Cero desbordes, verificado en emulador

Petición: "no quiero ningún overflow". Se han eliminado **los diez** que había.

### Cómo se localizaron

El volcado de Flutter incluye la línea exacta (`home_screen.dart:4574:15`),
pero **solo si la excepción no se drena con `takeException()`**. El primer
intento las drenaba para contarlas y perdía la traza; una sonda que las deja
dumpear dio las siete primeras de golpe.

### Los diez, uno por uno

| Dónde | Qué pasaba |
|---|---|
| Cabecera del Dashboard | Título con `letterSpacing 4` + dos rayas + dos iconos |
| Panel de dinero | Fecha larga junto al saldo en millones |
| Ficha del peleador | `LIGHTWEIGHT (155 LBS) • 12-3` al lado del badge de rango |
| Botón táctil de la ficha | Etiquetas largas con `letterSpacing 1,5` |
| PERFIL — Legado | 'CONTENDIENTE' a 22px + cinco insignias (V/D/E/KO/SUB) |
| BIZZ — Contrato | Los tres datos con bolsas de seis cifras |
| BIZZ — Slot libre | "Slot 2 libre — las marcas te contactarán" |
| RANK — Campeón | Defensas + fecha; y la cabecera de categoría de peso |
| SOCIAL — Perfil | Contador de seguidores + "seguidores" |
| Menú principal | 'MMA MANAGER' a 28px con `letterSpacing 6` |

Patrón único en los diez: **un `Text` con `letterSpacing` dentro de un `Row`
sin `Flexible`, `Expanded` ni `FittedBox`**. Al meter algo al lado de un texto
en una fila hay que dejarle una vía de encogerse.

Ojo con `FittedBox`: dentro el ancho es **no acotado**, así que un `Flexible`
o `Expanded` como hijo es un error de layout ("RenderFlex children have
non-zero flex but incoming width constraints are unbounded"). O uno u otro.

### El test que lo sostiene

`test/overflow_test.dart` recorre las **seis pestañas a cuatro anchos**
(320, 360, 390 y 412 dp) con el peor caso: nombre larguísimo, saldo de siete
cifras, oferta de pelea, contrato de la UFC y momentos acumulados. Exige cero.

### Lo que solo se vio en el emulador

Dos defectos que **ningún test habría cazado**, porque estaban fuera del
Dashboard o no eran errores de layout:

1. **El menú principal desbordaba 22px.** Los tests solo cubrían `HomeScreen`.
2. **Faltaban todas las tildes de la segunda tanda de decisiones**: se escribió
   por script en ASCII y en el juego salía "TE INVITAN A UN COMBATE DE
   EXHIBICION INFANTIL", "un sabado entero", "companero", "Tu publico son
   chavales". Restauradas revisando también las ambiguas a mano (`tú`/`tu`,
   `estás`/`estas`, `más`/`mas`, `día`/`dia`).
3. **"POTENCIA" se partía en dos líneas** en la comparativa de stats del rival:
   la etiqueta tenía 40px fijos. Ahora 56.

Verificado en el emulador de punta a punta —menú, creación de personaje,
Dashboard, las seis pestañas con scroll, popup de decisión, diálogo de
resultado y crónica "ESTOS DÍAS"— con `adb logcat` limpio: **0 desbordes**.

87 tests en verde. `flutter analyze` en 177 issues, 0 errores.

## El diálogo de consecuencias, al mismo chasis

El popup de decisión gustó y el de consecuencias desentonaba justo detrás: era
un `AlertDialog` de serie —fondo plano, título a la izquierda, un `TextButton`
suelto abajo— y aparecía un segundo después de la tarjeta del evento.

Ahora usa el mismo `_decisionCard`, en su modo de una sola opción (aquí no hay
nada que elegir, solo enterarse): banda de cabecera con icono y etiqueta
**RESULTADO** más el título del evento, cuerpo centrado con la consecuencia
literal, y el botón ENTENDIDO con el borde de acento.

Verificado en emulador: *"MAREO EN EL CORTE DE PESO — -15 fatiga · +3
resistencia a lesiones · -8 moral · El equipo se asusta. Das el peso por los
pelos."*

Con esto, TODO lo que sale en un popup del juego comparte chasis: decisiones,
consecuencias, retirada y rescate de deuda. Las tres excepciones acordadas
(ofertas de combate, de representante y la tarjeta opcional del vídeo) siguen
inline en el Dashboard.

## Pasar los días sin scrollear

El bucle real del juego es pulsar "avanzar" cada pocos segundos, y había que
scrollear tres veces para llegar al botón. La ficha del peleador con el radar
ocupaba media pantalla y empujaba la acción y las ofertas hacia abajo.

Tres cambios, los tres a propuesta del jugador tras verlo en el emulador:

1. **Arriba va solo la tira compacta del peleador** (`_buildFighterStrip`):
   badge de rango con el corte en diagonal, apodo, nombre, categoría y récord.
   La ficha completa con el radar sigue intacta en PERFIL, que es donde se
   consulta. Se ganan ~700px de alto en el Dashboard.
2. **La acción diaria se queda donde estaba**, al final. Ya no hace falta
   moverla: con la tira compacta entra en pantalla sola.
3. **La barra de fatiga se pinta siempre, aunque marque 0%.** Antes aparecía
   solo con fatiga > 0, así que el botón de avanzar subía y bajaba entre un
   día y el siguiente y había que buscarlo.

Verificado en emulador: con oferta de liga activa, y también con pelea
programada (que añade el calendario del combate), el botón **AVANZAR 2 DÍAS**
queda entero en pantalla sin tocar el scroll.

Nota de diagnóstico: durante la comprobación la app dejó de arrancar y se
quedaba en el splash. **No era el código** — se compiló la versión anterior al
cambio y hacía exactamente lo mismo (0 frames). Era el emulador ahogado
(`lowmemorykiller: device is not responding`, disco al 85%). Un `adb reboot`
lo resolvió. Merece la pena hacer ese experimento antes de culpar a un cambio.

### Ajuste final del Dashboard

Tras verlo en el emulador, tres recortes más hasta que el día entero cabe en
una pantalla sin tocar el scroll:

- **Calendario de pelea compactado**: de cinco filas centradas (título, rival
  grande, fecha, chip de cuenta atrás y botón) a tres. El rival y la cuenta
  atrás comparten línea, la fecha baja con su icono y el botón de ficha va más
  fino. **No se ha quitado ni un dato.**
- **Bloque "ESTOS DÍAS" eliminado** del Dashboard. Los momentos siguen
  ocurriendo y siguen moviendo fatiga, moral y stats — solo dejaron de
  listarse, porque la lista empujaba el botón de descansar fuera de vista.
- **Línea de camp sin la fatiga duplicada**: la barra justo debajo ya la da.

Resultado verificado en emulador: tira del peleador, fatiga/moral, tarjeta de
estado, ACCIÓN DIARIA con **AVANZAR 2 DÍAS** y **Descansar** — todo visible de
una vez, tanto con oferta de liga activa como con pelea programada.

## Todo inline, sin popups y sin scroll

Iterado en el emulador con el jugador delante. Estado final del Dashboard:

- **Nada sale en popup.** Los eventos y sus consecuencias se resuelven en su
  tarjeta dentro de la página, con el resto atenuado y bloqueado por el
  `Opacity` + `IgnorePointer`. Se probó centrado y anclado arriba y no gustó
  ninguno de los dos: la tarjeta en el flujo es lo que se queda. El único
  diálogo que sobrevive es el rescate de deuda, bloqueante por definición.
- **El resultado también es una tarjeta**, con el mismo chasis y un solo botón.
- **Ningún aviso al pulsar nada**: fuera la notificación flotante del resultado
  de entrenar y fuera también su línea fija, que tampoco se quería.
- **Tira compacta del peleador** en vez de la ficha con el radar (que sigue
  entera en PERFIL): badge de rango centrado a la izquierda del nombre, y el
  bloque de texto centrado en el hueco.
- **Calendario de pelea a tres filas** en vez de cinco, sin perder datos.
- **Banner del KOTS apretado** para que el torneo tampoco pida scroll.
- **Barra de fatiga siempre visible**, aunque marque 0%, para que el botón de
  avanzar no baile de sitio entre un día y otro.
- **Tarjeta de dinero extra**: del 5% al 1% por avance y solo por debajo de
  8.000 de saldo, en vez de 50.000.
- Un evento cuyas dos opciones tienen el mismo texto (el de campeón mundial
  amateur) pinta **un solo botón** en vez de dos idénticos.

Solo hay que scrollear cuando llegan ofertas de liga o de representante, que
es justo lo que el jugador aceptó.

87 tests en verde. `flutter analyze` en 179 issues, 0 errores.

## Redes sociales de solo lectura

Petición: "que no deje ni publicar ni contestar nada, solo se pueda ver qué
ponen de ti y cuando tengas pelea seleccionar trash talk o lo otro".

- **Fuera el bloque PUBLICAR**, con sus cuatro frases hechas que daban
  seguidores. Las redes son una ventana a lo que se dice de ti, no otra
  herramienta que exprimir.
- **Las menciones pasan a solo lectura.** Eran un carrusel con botones de
  responder e ignorar; ahora se listan las últimas cuatro bajo el título
  **HABLAN DE TI**, con la misma tarjeta de post que el resto del feed.
- **El trash talk se queda**, intacto, porque solo aparece con pelea firmada y
  sí es una decisión de carrera: cambia carisma, moral y seguidores, y el
  motor lo recoge en `resolveTrashTalkAfterFight`.

Un detalle que había que resolver: el punto rojo del tab SOCIAL se marcaba al
responder o ignorar cada mención. Sin esos botones se habría quedado encendido
para siempre, así que ahora **entrar en el tab cuenta como haberlas leído**. Y
la lista muestra las últimas menciones estén marcadas o no — si filtrara por
no vistas, la pantalla se quedaría en blanco justo al abrirla.

87 tests en verde. `flutter analyze` en 177 issues, 0 errores.

## Las noticias, en tercera persona

Las publicaciones del feed se dirigían al jugador en segunda persona —"Has
sido seleccionado para representar a tu país", "Te ofrecen tu primer
contrato"— como si el periódico le hablara a él. Son noticias para todo el
mundo, así que van con su nombre y en tercera:

> 🌍 Marcos Delgado ha sido seleccionado para representar a su país en el
> CAMPEONATO MUNDIAL AMATEUR DE MMA (IMMAF). Formato torneo: tres peleas.
> Quien las gana todas se corona Campeón; quien cae, queda eliminado y pasa al
> circuito profesional.

Reescritas **24 noticias** en total: la convocatoria del IMMAF, las ofertas de
liga y de representante, el corte por derrota, el título amateur, los avisos de
que las promotoras no se mueven, las inversiones hundidas, el rating de prensa,
la marca personal, el KOTS y los contratos firmados y rescindidos.

De paso se arregló una duplicación que se veía en pantalla: el mismo post
salía en **HABLAN DE TI** y otra vez justo debajo en **FEED**. El feed general
excluye ahora lo que ya se muestra arriba.

87 tests en verde. `flutter analyze` en 177 issues, 0 errores.

## Progresión: dos bugs y una reestructuración

Medido antes de tocar nada, simulando carreras completas:

| Tras 3 años | Media | vs UFC (80) |
|---|---|---|
| Jugando **perfecto** | 69,5 | −10,5 |
| Jugando **descuidado** | 66,2 | −13,8 |

**Tres puntos de diferencia** por hacerlo todo bien durante tres años. Jugar
bien no compensaba y todas las carreras acababan pareciéndose.

### Bug 1: el gimnasio aplastaba a todo lo demás

El bono de gimnasio se **sumaba** al final (+8 planos) sobre una base que en la
zona élite vale 2,4. El gimnasio decidía el 80% de la mejora y daba igual el
talento, la visión de pelea o la fatiga. Ahora **todo multiplica**, así que los
factores se componen: gimnasio × talento × visión × fatiga. Hacerlo todo bien
se nota exponencialmente y descuidar cualquiera de los cuatro se paga.

También se enganchó al mismo sistema el crecimiento de las stats principales,
que iba con una probabilidad plana del 4% ajena a todo lo que hiciera el
jugador — y son la mitad de la media que exigen las ligas.

### Bug 2: la visión de pelea era imposible de subir

`_tryMainStatGrowth` sumaba puntos de `fightIq`, pero
`syncStatsFromSubSkills()` la **recalcula desde cero en cada sesión**. Todo lo
que sumaba se borraba al instante: medido, la visión se quedaba clavada en 60
los cuatro años, por mucho que se entrenara. Y como es uno de los cuatro stats
del requisito de liga, la carrera topaba ahí.

Arreglado dejándola **derivada a propósito** de movimiento, trabajo de guardia,
defensa de sumisión y defensa de clinch. Es además la mecánica que se buscaba:
quien entrena lo táctico sube la visión, y la visión acelera TODO el
aprendizaje posterior. Medido con el arreglo puesto:

| Plan de entrenamiento | Visión a 2 años | a 4 años |
|---|---|---|
| Jab + derribos | 60 | 60 |
| Movimiento + guardia | 66 | 67 |

Saber qué entrenar se paga solo, que es exactamente lo que se pedía.

### Bug 3: cardio de maratoniano sin manos

El cardio no miraba el techo de la carrera y se disparaba a **99** mientras el
golpeo se quedaba en 65. Ahora respeta `potentialCap` como el resto.

### Lo que queda por hacer

**El golpeo y la lucha siguen subiendo demasiado despacio**: 62 → 65 en cuatro
años entrenando sin parar. La causa es estructural: `striking` es la media de
CINCO sub-habilidades y solo se pueden entrenar dos por sesión, así que subir
el stat un punto exige cinco puntos de sub-habilidad. Llegar a 80 pide subir
las cinco a 80.

No lo he tocado porque arreglarlo bien significa decidir cómo reparte el
entrenamiento (¿derrama a las relacionadas?, ¿pesa más la entrenada?) y eso
cambia el equilibrio de todo el juego. Es la siguiente pieza, y merece hacerse
a conciencia, no de pasada.

87 tests en verde. `flutter analyze` en 177 issues, 0 errores.

### El cuello de botella, resuelto

`striking` es la media de CINCO sub-habilidades y solo se entrenan dos por
sesión: subir el stat un punto exigía cinco puntos de sub-habilidad. Medido,
62 → 65 en cuatro años entrenando sin parar.

**Una sesión desarrolla toda la disciplina.** La habilidad elegida sube a ritmo
completo y sus hermanas de categoría a la mitad — una tarde de boxeo no mejora
solo el jab, también la guardia, el desplazamiento y el timing. Especializarse
sigue mereciendo la pena porque la entrenada va muy por delante.

**El talento abre mucho más el abanico**: `talentMult` iba de 0,45 a 1,65 y un
generacional aprendía solo el triple que uno de oficio, lo que hacía que todas
las carreras acabaran pareciéndose. Ahora va de **0,40 a 2,10**.

### Resultado medido (14 carreras por escenario)

| Objetivo | Jugando perfecto | Jugando descuidado |
|---|---|---|
| **KSW (71)** | 14/14 · edad media **22,9** | 14/14 · edad media 24,4 |
| **ACA (75)** | 14/14 · edad media **24,5** | 14/14 · edad media 29,5 |
| **UFC (80)** | **10/14** · antes a los **27** | **1/14**, y a los 34 |

Es exactamente la forma buscada:

- Llegar a la UFC **joven (27) es posible pero raro**: solo con techo alto,
  gimnasio bueno, fatiga gestionada y entrenando lo táctico para que la visión
  de pelea acelere el resto.
- **4 de cada 14 no llegan nunca** ni jugándolo todo bien: son las carreras de
  techo limitado. Cada carrera es un mundo.
- Jugando mal, la UFC está prácticamente cerrada (1/14) y lo que sí cambia es
  el ritmo: cinco años de diferencia para llegar a ACA.

87 tests en verde. `flutter analyze` en 177 issues, 0 errores.

### Consistencia: los camps también derraman

El derrame por disciplina se había añadido al entrenamiento normal pero **no al
campamento**, que va por otra función (`conductCampWeekTrainingMulti`).
Resultado: una semana de camp desarrollaba el golpeo más despacio que una
sesión suelta, justo al revés de lo que debe ser. Replicado ahí, y a mejor
ritmo (0,6 frente a 0,5) porque el camp es trabajo intensivo.

**Sin verificar del todo.** Al medir camp contra entrenamiento suelto salía
+1,0 frente a +1,6, pero la comparación no es limpia: el camp tiene riesgo de
lesión y en la sonda, al no avanzar semanas, la lesión nunca curaba y las
sesiones restantes se perdían. Habría que medirlo con el calendario corriendo
para saber si el camp compensa de verdad su riesgo. Queda pendiente.

87 tests en verde. `flutter analyze` en 177 issues, 0 errores.

## Progresión con peleas de por medio

Las mediciones anteriores eran entrenamiento puro. Repetidas con el bucle
real —aceptar contratos y peleas, hacer el camp cuando hay combate firmado,
resolverlo con el motor y aplicar la experiencia— apareció un problema serio:

**La experiencia de combate aplanaba la diferencia entre jugar bien y jugar
mal.** Llegar a ACA costaba lo mismo entrenando perfecto (27,3 años) que a
medias (27,2), y el jugador descuidado alcanzaba la UFC 5 de 12 veces. Las
peleas llegan igual sin importar cómo entrenes, y repartían tanta mejora que
el trabajo dejaba de contar.

`applyFightExperience` daba 3 mejoras por victoria con finalización, 2 por
decisión y 1 por derrota. Bajado a **2 / 1 / 1**: una pelea enseña, pero no
puede sustituir al trabajo.

### Resultado final (12 carreras por escenario, con peleas)

| Objetivo | Jugando perfecto | Jugando descuidado |
|---|---|---|
| **KSW (71)** | 12/12 · **22,3** años | 12/12 · 24,0 |
| **ACA (75)** | 12/12 · **24,6** años | 9/12 · 28,9 |
| **UFC (80)** | 10/12 · el primero a los **24** | 7/12 · a los 32,4 |

Ahora sí se cumple el objetivo: **entrar joven en la UFC (24) es posible pero
raro** —solo con techo alto, buen gimnasio, fatiga gestionada y entrenando lo
táctico—, la diferencia por jugar bien vuelve a ser de cuatro o cinco años, y
sigue habiendo carreras que no llegan nunca.

El jugador descuidado acaba llegando 7 de 12 veces, pero a los 32: le da para
pisar la UFC, no para hacer carrera allí. Parece el equilibrio correcto.

87 tests en verde. `flutter analyze` en 177 issues, 0 errores.

## El prospecto irrepetible entra a los 22

Con la curva anterior lo antes que se llegaba a la UFC eran 24 años, incluso
siendo generacional y jugándolo todo perfecto.

Dos cambios, y uno descartado por el camino:

- **La curva del talento pasa a no lineal** (`0,40 + (talento/100)^1,6 × 2,40`).
  Con la recta el medio y la cola alta iban demasiado juntos. Ahora el
  peleador corriente apenas cambia y el extremo despega:
  talento 20 → 0,57 · 50 → 1,19 · 70 → 1,77 · **95 → 2,61**.
- **Un prospecto irrepetible no empieza siendo del montón.** A los 21 ya lleva
  media vida entrenando, así que arranca con ventaja proporcional al talento:
  +9 el generacional, +6 la gran promesa, +3 el prometedor, +1 el correcto y
  nada el limitado. Sin esto, llegar a la UFC a los 22 exigía subir 18 puntos
  de media en un solo año, y no hay curva de aprendizaje sana que lo permita
  sin acelerar de paso a todo el mundo.
- **Descartado**: subir el techo por sesión de 36% a 55% no movió la aguja
  (24 años antes y después). El freno no estaba ahí, así que la subida se
  quedó pero no es la que resuelve el problema.

### Resultado por tipo de carrera (10 carreras cada uno, juego perfecto)

| Tipo | Frecuencia | Edad al llegar a la UFC |
|---|---|---|
| **Irrepetible** | 4% | **22** |
| Gran promesa | 13% | 23-24 |
| Prometedor | 23% | 27-28 |
| Correcto | 34% | 29-31 |
| Limitado | 19% | 4 de 10, y a los 32+ |

Cada escalón de talento se separa del siguiente con claridad, el irrepetible
entra a los 22 y el limitado sigue sin llegar la mayoría de las veces.

87 tests en verde. `flutter analyze` en 177 issues, 0 errores.

## AKO se queda con las divisiones que existen

African Knockout tiene **dos divisiones reales**: ligero (17 peleadores) y
pluma (16), ambas verificadas en su día. Las otras seis se habían creado
artificialmente y se rellenaron con **4 peleadores de plantilla cada una**,
con nombres panafricanos genéricos inventados.

Eliminados los **24**. La liga se queda con lo que existe de verdad.

### Un hallazgo que queda pendiente (cerrado en noviembre de 2026)

Sin nada que corregir: el renombrado por derechos posterior alteró todos los
nombres a propósito, y estos encajan en ese criterio.

En el peso ligero de AKO hay nombres que parecen **reales pero corrompidos**,
no inventados: `Kamar Usmany` (¿Kamaru Usman?), `Modib Maig` (¿Modibo
Maiga?), `Salif Dio`, `Abas Baro`, `Mamadu Sako`. Truncados o mal
transcritos. No se han tocado porque corregirlos exige identificar a quién se
refiere cada uno, y para peleadores africanos regionales no hay fuente en
bloque. Queda anotado para revisarlo uno a uno.

**Total: 2.401 peleadores.** 87 tests en verde, `flutter analyze` en 177
issues y 0 errores.

## Retirada verificada en emulador, y el salón de la fama

### La retirada, vista por fin

Recorrida de punta a punta: botón "COLGAR LOS GUANTES" al pie del PERFIL,
confirmación con el chasis unificado en rojo, y la pantalla de legado completa
—récord, tasa de finalización, amateur, la rejilla de peleas/logros/ligas/saldo,
"LA VICTORIA QUE TE DEFINIÓ", dónde peleaste y el veredicto—. Cero desbordes.

**Bug que solo se veía mirándola**: ponía *"24 años · **2026 años de
carrera**"*. Restaba 1 al año en vez de contar los transcurridos. Arreglado con
`kAnoInicial = 2026` y un `clamp`. Los tests de render no lo cazaban porque la
pantalla se dibujaba perfecta, solo que con un número absurdo.

Comprobado también que el botón **no aparece siendo amateur**, que es lo
correcto: no hay carrera que retirar todavía.

### Salón de la fama (`lib/career_legacy.dart`)

Retirarse no dejaba poso: se perdía todo al empezar de cero, así que no había
razón para retirarse en vez de dejar de jugar. Ahora cada carrera terminada se
guarda en su **propia clave** de almacenamiento, separada de la partida:
`SaveGame.delete()` borra el guardado en curso y el salón sobrevive.

La pantalla de legado lista las carreras anteriores con récord, títulos y rango,
más el total de cinturones acumulados entre todas.

Cubierto con 8 tests, incluidos los tres que de verdad importan: **borrar la
partida no borra el salón**, un guardado corrupto no deja al jugador sin juego,
y la lista no crece sin límite (tope de 20, se conservan las recientes).

### CLAUDE.md estaba desactualizado

Decía que `fighter.dart` y `fighter_database.dart` no se modifican. Se
modifican, y mucho. Corregido, y añadido un aviso de que el registro real está
en este documento.

95 tests en verde. `flutter analyze` en 177 issues, 0 errores.

## El final de la carrera dependía de un reloj, no de la carrera

Medido sobre 20 carreras completas hasta la retirada: **las 20 terminaban
igual**, por desgaste, a los 41-42 años y con 42 peleas. Los otros tres motivos
de retirada no se disparaban nunca.

La causa: `applyAgeDecline` restaba 1 a tres stats cada seis meses desde los 35
para todo el mundo. Como `bodyWear = 300 − (barbilla + cardio + potencia)`, a
los 40 clavados el desgaste llegaba a 30 y saltaba el umbral. Un reloj, no una
consecuencia de cómo hubieras jugado.

### El declive ahora depende del cuerpo que te toca

`injuryProneness` (45-85, se sortea al empezar la carrera) es **resistencia**.
Un cuerpo de cristal empieza a romperse a los **31** y se desgasta el doble de
rápido pasados cuatro años; uno de hierro aguanta hasta los **36** y se
deteriora despacio.

### Umbrales bajados a lo que se ve en el deporte

| Motivo | Antes | Ahora |
|---|---|---|
| Licencia no renovada | 43 años | 41 |
| Daño acumulado | 38 años y barbilla ≤60 | 34 y ≤72 |
| Nadie te firma | 36 años y 4 derrotas | 33 y 3 |
| El cuerpo no responde | 40 años y desgaste ≥30 | 35 y ≥22 |

**Resultado medido: la edad media de retirada baja de 41,8 a 38,7 años**, más
cerca de los 35-38 reales.

### Lo que NO he podido confirmar

Sigue saliendo el desgaste como motivo en el 100% de las simulaciones, incluso
con un peleador flojo. El motivo es una limitación de la sonda, no del juego:
**`takePermanentDamage` solo se invoca desde la resolución de pelea en la UI**,
no desde el motor, así que una simulación nunca acumula daño permanente y la
ruta de "daño acumulado" no puede dispararse. En partida real sí se llama.

Para verificar la variedad de finales haría falta una sonda que replique
también esa parte de la UI, o comprobarlo jugando. Queda pendiente.

95 tests en verde. `flutter analyze` en 177 issues, 0 errores.

## Corrección: el daño permanente sí lo aplica el motor

En la entrada anterior escribí que la ruta de retirada por daño no se
disparaba porque `takePermanentDamage` **solo se llamaba desde la UI**. Es
falso: lo llama `fight_engine.dart` en cada KO. La conclusión estaba mal.

El motivo real era el coste: **2 puntos de barbilla por nocaut brutal**. Como
la retirada por daño exige bajar de 72 partiendo de 100, hacían falta
**catorce nocauts** para activarla. Por eso las 20 carreras medidas terminaban
todas por desgaste de edad: la otra ruta existía pero era inalcanzable.

Subido a **5 puntos por KO**, y **más con un cuerpo frágil** (`injuryProneness`
por debajo de 70 añade 1 o 2 de castigo). Seis o siete nocauts serios acaban
con una carrera, que es lo que pasa en la realidad. Las sumisiones con lesión
pasan de 2 a 4 de potencia.

Cubierto con tres tests: que bastan 8 nocauts o menos incluso con el cuerpo
más duro, que un cuerpo frágil se rompe antes que uno de hierro, y que ganando
no se acumula desgaste.

También se ajustaron los nombres de dos tests que seguían describiendo los
umbrales viejos (43 años, cuatro derrotas) cuando ya eran 41 y tres: pasaban
igual, pero engañaban a quien los leyera.

95 tests en verde. `flutter analyze` en 177 issues, 0 errores.

## Cada carrera termina como se ha vivido

La simulación anterior estaba mal por mi culpa: llamaba a
`rollCareerPotential()` **después** de fijar las stats, y ese método re-sortea
el talento y ahora además regala stats de salida. El "peleador flojo" salía
convertido en uno bueno, ganaba casi siempre y nunca acumulaba daño — de ahí
que todo terminara por desgaste.

Repetida fijando el potencial a mano y con rivales que pegan:

| Escenario | Edad media | Cómo termina |
|---|---|---|
| Buen prospecto que gana | 37,3 | **desgaste** 12/12 |
| Mediocre que encaja | 33,7 | **daño** 8 · **derrotas** 4 |
| Cuerpo de cristal | 34,0 | **daño acumulado** 12/12 |
| Carne de cañón | 33,0 | **tres derrotas seguidas** 12/12 |

Cuatro formas de llevar una carrera, cuatro finales distintos. El que gana
llega a los 37 y se retira porque el cuerpo ya no da; el que encaja nocauts se
va a los 34 con la barbilla rota; el que pierde sin parar se queda sin
teléfono a los 33.

Nadie se retira ya por la vía de la licencia a los 41: es el tope de
seguridad, para el que consiga esquivar todo lo demás.

**Un aviso para futuras sondas**: el mensaje de retirada por daño también
contiene la palabra "licencia" (*"te retiran la licencia por tu propia
seguridad"*). Al clasificar motivos hay que mirar "daño" ANTES, o se cuentan
mal — me pasó en la primera medición de esta tanda.

95 tests en verde. `flutter analyze` en 177 issues, 0 errores.

## ¿Se puede ser campeón? Sí, y funciona bien

Nunca se había verificado la promesa central del juego. Medido:

| Liga | Llegan a campeón ganando | Ruta típica |
|---|---|---|
| **KSW** | 8/8 | 99→15→12→8→6→3→2→**0** (7 peleas) |
| **UFC** | 8/8 | 99→99→99→99→13→10→7→3→2→1→**0** (10 peleas) |

Siendo el aspirante #1 y viniendo de ganar, **24 de cada 40 ofertas son por el
cinturón**. Ganar al campeón registra el título y te pone en rango 0. En la UFC
hay que pasar antes por cuatro rivales sin clasificar, lo cual tiene sentido.

En AFL nunca hay oferta titular, y es correcto: esa liga no reparte cinturones.

### La primera medición dio un falso positivo de bug

Mi primera sonda concluyó que el título era **inalcanzable** (0 de 40 ofertas).
Era la sonda: el emparejamiento mira `player.history.first.result` para saber
cómo fue tu última pelea, y **la UI inserta con `insert(0, ...)`, así que la
primera del historial es la más reciente**. Mi sonda no ponía historial, dejaba
`lastRes` vacío, caía en otra rama y nunca ofrecía al campeón.

Es la tercera vez esta sesión que una sonda mal montada me hace acusar al juego
de un fallo que no tiene. Queda anotado en el propio test para el siguiente.

Cubierto con `test/title_path_test.dart`: escalada del ranking hasta el
cinturón en las dos ligas, frecuencia de la oportunidad titular, registro del
título y que las ligas de entrada no inventen campeones.

99 tests en verde. `flutter analyze` en 177 issues, 0 errores.

## El tutorial estaba desfasado, y una ficha era falsa

Se escribió antes de media sesión de cambios. Tenía una ficha **activamente
falsa**: decía que el Fight IQ sube entrenando *Sprawl, Sumisiones y Grappling
táctico*. Desde que se arregló el bug que lo borraba en cada sesión, deriva de
**Movimiento, Trabajo de Guardia, Def. Sumisión y Def. Clinch** — y ninguna de
las tres cosas que decía la ficha es una de ellas. Un jugador que siguiera esa
guía entrenaba justo lo que NO le subía la visión de pelea.

Peor aún: no mencionaba lo más importante que se puede saber del juego, que la
visión de pelea **multiplica todo el aprendizaje posterior**.

### Fichas corregidas y añadidas en ENTRENAMIENTO

- Fight IQ: de dónde sale de verdad, y que acelera el resto de la carrera.
- Que una sesión desarrolla toda la disciplina, no la habilidad suelta.
- Que la fatiga se paga (al 50% pierdes casi el 40% del rendimiento).
- Que cada carrera nace con un techo distinto y se descubre jugando.

### Tres secciones nuevas

El tutorial pasa de 4 a 7 apartados:

- **DECISIONES** — que pasan cosas entre día y día, que toda opción tiene
  consecuencia y se te dice cuál, y que no hay opción correcta.
- **EL CINTURÓN** — cómo se escala el ranking, cuándo llega la oportunidad
  titular y que las defensas pesan más que una victoria normal.
- **EL FINAL** — las formas de terminar una carrera, el cuerpo que te toca,
  la retirada voluntaria y el salón de la fama.

Verificado en emulador: los 7 apartados abren y se leen bien, sin desbordes.

99 tests en verde. `flutter analyze` en 177 issues, 0 errores.

---

## Economía y progresión de ligas a lo largo de una carrera

Medido con sondas temporales sobre 8 carreras completas (2200 avances cada
una, de los 21 a la retirada). **Las cuatro primeras mediciones fueron falsas**
y merece la pena dejar por escrito por qué, porque cualquiera que vuelva a
sondear esto va a tropezar con lo mismo.

### Lo que parecía y no era

La primera lectura decía que el peleador **quebraba a los 25 y se quedaba
clavado en el suelo de deuda (−5000) el resto de la carrera**, con 0
patrocinadores y sin salir nunca de la AFL. Nada de eso era del juego:

| Lo que medí | Por qué era mentira |
|---|---|
| 0 patrocinadores en toda la carrera | Las ofertas de patrocinio **no llegan por `pendingSponsorOffer`**: llegan como `pendingEvent` con `'PATROCINIO'` en el título. La sonda hacía `pendingEvent = null` cada iteración "para quitar ruido" y tiraba todas. |
| Quiebra permanente desde los 25 | Consecuencia de lo anterior: sin patrocinios no hay un solo ingreso pasivo, y los 128 eventos (que también mueven dinero) se descartaban. |
| Solo llega la oferta de IMMAF | El **constructor de `Manager` ya deja puesta** la oferta del torneo amateur. La sonda la leía en la iteración 0 sin avanzar una sola semana. |
| Nunca sale de la AFL, ni con récord 85-7 | `fightsLeftOnContract` **solo se descuenta en `home_screen.dart:490`**. En headless el contrato no caduca nunca → no hay agencia libre → no hay ofertas de otras ligas. |

### Lo que dice la medición ya corregida

Firmando patrocinios y resolviendo los eventos como haría un jugador:

| Edad | Saldo medio |
|---|---|
| 22 | $18.067 |
| 25 | $20.940 |
| 28 | $35.968 |
| 31 | $42.801 |
| 34 | $33.017 |
| 37 | $43.162 |

Avances en quiebra: **15** sobre ~17.600. Patrocinadores activos al final:
**2,9 de 3**. La economía está sana y la curva sube con la carrera, con un
bache a los 34 (gastos de gimnasio caro + bolsas irregulares) que es
justamente la tensión que debe haber.

### Progresión de ligas: funciona

Un profesional 12-2 con stats de 74, en agencia libre, recibe en 60 avances:
**KSW 33/40, Cage Warriors 5/40, GFN 2/40**. Ni AFL ni IMMAF vuelven a
llamarle. El escalón funciona; lo que fallaba era la sonda.

### Hallazgo estructural pendiente

La lógica de una pelea profesional (bolsa, PPV, moral, rivales, récord, KOs,
robo de ranking, rachas, puntos de habilidad y el descuento del contrato) vive
**dentro de `home_screen.dart`**, no en `Manager`. Consecuencias:

- Ninguna simulación headless puede recorrer una carrera de verdad.
- Esa lógica —de las más importantes del juego— **no está cubierta por
  ningún test**.

Es el mejor candidato para la próxima mejora: extraerla a un método del
`Manager` y dejar la UI llamándolo.

### Tests añadidos

`test/economy_test.dart` (4 tests), con las tres trampas documentadas en la
cabecera del fichero para que no vuelvan a costar cuatro mediciones:

- un profesional probado y libre recibe ofertas de ligas mejores (y ni AFL ni
  IMMAF vuelven a llamarle);
- nadie ficha a un 0-0 de nivel 50 para una liga de élite;
- los patrocinios llegan como evento y se pueden firmar;
- firmar patrocinios mantiene la carrera a flote sin peleas.

15 ficheros de test, **100 tests en verde**. `flutter analyze` en 177 issues,
0 errores.

---

## Sacar la pelea profesional de la UI, y una partida jugada en emulador

### El refactor

La resolución de una pelea profesional —bolsa, PPV, moral por pelear en casa
o fuera, rivales, récord, KOs, daño permanente, robo de ranking, rachas,
punto de habilidad, historial, campeón, prensa, logros y el descuento del
contrato— vivía **dentro de `home_screen.dart`**, unas 170 líneas dentro de
un `setState`.

Ahora es `Manager.resolveProfessionalFight(...)`, que devuelve un
`FightSettlement` con lo único que sigue siendo de UI: el PPV para anunciarlo,
si se desbloqueó punto de habilidad y el aviso de salto de techo.

Lo que desbloquea, además de poder leerlo:

- `test/pro_fight_resolution_test.dart` (7 tests) cubre por primera vez la
  lógica más importante del juego.
- Uno de esos tests **recorre una carrera headless y comprueba que sale de la
  liga de entrada**. Antes era imposible: el contrato solo se descontaba en la
  UI, así que en simulación no caducaba nunca.

### Bugs encontrados jugando en el emulador

Se creó una partida y se jugó el torneo amateur completo. Lo que salió:

| Qué pasó | Arreglo |
|---|---|
| Creé un peleador, firmé el torneo, cerré la app y **la partida no estaba**. En `shared_prefs` no existía `mma_manager_save_v1`. El autoguardado solo corría al entrenar, pelear o retirarse: crear la carrera no guardaba nada. | Se guarda al arrancar la carrera y al firmar o rechazar una liga. Verificado: aparece "CONTINUAR PARTIDA" tras reiniciar. |
| **Dos anuncios intersticiales en menos de dos minutos** desde crear la partida. El dado del 30% no tenía ningún tiempo mínimo entre anuncios. | Enfriamiento global de 5 minutos entre intersticiales. |
| Las tarjetas oficiales numeraban las rondas **desde R0**. `_scoreTheRound` puntúa antes de `currentRound++`, así que el `- 1` sobraba. | Corregido y fijado con un test. Verificado en emulador: ya sale "R1 \| ... R2 \| ...". |
| Salió **"Infiltración Antes de la Pelea"** ("llegar bien al sábado") con el panel diciendo "Esperando la llamada de los promotores". En todo el catálogo había **una sola** comprobación de `scheduledFight`. | 19 eventos envueltos en `_soloConPelea`. Test nuevo que recorre el catálogo sin pelea firmada. |
| Tildes ausentes en lo que se lee en **cada** pelea: "El arbitro detiene", "Sumision por Tap", "Parada Medica", "Posicion dominante", "REVERSION!". Y en eventos: "Infiltracion", "comparacion", "asociacion", "Trafico", "Mas fuerza". | Corregidas. |
| La tarjeta de partida guardada pintaba `Save Test ""` con el apodo vacío, y lo mismo la ficha de los **70 peleadores de la base sin apodo**. | Se omiten las comillas si no hay apodo. |
| Snackbars al pulsar en el dashboard (firmar representante, renovar contrato) y en SOCIAL (trash talk / respetar), pese a que ya no debe haber notificaciones por pulsar. Los de social además repetían literalmente el mensaje que acababa de aparecer en el feed de debajo. | Eliminados. Los de construir gimnasio y BIZZ se quedan como estaban. |

### Trampa que costó cuatro mediciones

Al condicionar los eventos usé `'el camp'` como subcadena y también casó con
**"el campeonato"** y **"el campamento"**: acabé exigiendo pelea firmada a
doce eventos genéricos. El mismo fallo estaba en el test. Ahora ambos usan
límite de palabra, y queda avisado en el comentario del envoltorio.

### Lo que se vio funcionando

Panel sin scroll con y sin pelea; calendario compacto; badge de rango a la
izquierda del nombre; fatiga siempre visible; eventos y sus resultados inline
con el mismo chasis; consecuencias aplicadas y narradas ("+3 visión de pelea ·
-8 moral · +2 disciplina"); patrocinio y representante llegando como se
acordó; corte de peso y pesaje; motor de pelea con 132/97 golpes contra 54/21
en dos asaltos.

**109 tests en verde** (3 pasadas). `flutter analyze`: 175 issues, **0 errores**.

---

## Partida jugada entera en emulador: del debut amateur a la primera pro

Se jugó una carrera completa desde crear el peleador: torneo IMMAF (3-0,
campeón mundial amateur), contrato AFL y primera pelea profesional. Salieron
tres cosas más, dos de ellas graves.

### La pelea firmada no se guardaba

Firmé el combate, entrené medio camp, cerré la app, y al volver el panel decía
"Esperando la llamada de los promotores". `scheduledFight` **no estaba en el
JSON de guardado**: se perdían el rival, la fecha, la bolsa y todo el camp
invertido, sin ningún aviso.

Ahora se serializa (con el rival entero) y se restaura. Las partidas viejas
sin la clave simplemente cargan sin pelea, como hasta ahora. Cubierto por
`test/save_game_test.dart` y **verificado en el dispositivo**: cerré la app con
"vs IKER OTERO — faltan 28 días" y al abrir seguía ahí, con la fatiga y el
camp intactos.

Siguen sin guardarse `currentOffer`, `currentLeagueOffer` y los eventos
pendientes. Eso es mucho menos grave —se regeneran solos al avanzar— pero
queda anotado.

### Un camp son 22-35 pulsaciones del mismo botón

`_calculateCampWeeks` da 22-35 avances por pelea. El tiempo de juego es
realista (6-10 semanas, como un camp de verdad), pero repetir el mismo gesto
treinta veces no aporta nada, y era justo lo que había que evitar al alargar
el juego.

Botón nuevo **"Saltar al día de la pelea"**, que no regala nada:

- cada vuelta ejecuta la **misma** acción de camp elegida, con sus mismas
  ganancias y su misma fatiga;
- **se detiene en cuanto hay algo que decidir**: un evento, una oferta, una
  lesión, o la fatiga al 50% (que es cuando querrías descansar).

Medido en el dispositivo: una sola pulsación pasó de **62 a 28 días
restantes** (17 turnos), parándose sola al aparecer un evento. Después se paró
dos veces más por lesión de camp, exactamente como debe.

### Eventos que hablaban de una pelea que no existía (segunda pasada)

Jugando salió "APOSTAR POR TI MISMO — apostar fuerte a tu victoria" sin
ninguna pelea firmada. Van **20 eventos** condicionados con `_soloConPelea`, y
el test del catálogo cubre ya también `a tu victoria` y `antes de la pelea`.

### Verificación final del refactor, en el dispositivo

La primera pelea profesional (vs Iker Otero, AFL, $1.400) se resolvió por el
camino nuevo `Manager.resolveProfessionalFight`:

| | Antes | Después |
|---|---|---|
| Récord | 0-0-0 | **1-0-0 (1 SUB)** |
| Saldo | $13.200 | **$14.400** (bolsa menos comisión del agente) |
| Fecha | Día 18, Mes 11 | Día 20, Mes 11 |

Sin crash, sin excepciones de Flutter en `logcat`, sin overflows y sin ninguna
notificación al pulsar. Las tarjetas oficiales numeran **R1/R2/R3** y la
narración ya sale con tildes ("¡REVERSIÓN!", "Posición dominante").

**112 tests en verde** (3 pasadas). `flutter analyze`: **0 errores**.

---

## Dos sistemas que existían pero no hacían nada

Revisando los pendientes que nunca se habían tocado aparecieron dos features
a medio conectar. Las dos se veían en pantalla, así que el jugador creía que
funcionaban.

### Lesiones crónicas: eran decoración

Se creaban (30% al lesionarse entrenando), se guardaban, se pintaban en el
perfil — *"Grave: rodilla"* — y **no afectaban a absolutamente nada**. El
campo `flaredWeeks` estaba en el modelo desde el principio y no lo leía nadie.

Ahora un cuerpo roto se nota donde tiene que notarse, que no es perder un
combate suelto sino no poder volver a prepararse bien:

| Efecto | Cómo escala |
|---|---|
| Entrenas peor | −5% de rendimiento por punto de carga, hasta −45% con tres graves |
| Te lesionas más | +10% de riesgo por punto de carga |
| Recaes | Una grave recae ~3× más que una leve, y la fatiga alta lo dispara |

La carga va de 0 (sano) a 9 (tres graves). El perfil ahora explica el coste
en una línea: sin eso el jugador ve la lista y no entiende por qué de pronto
progresa la mitad de rápido.

Cubierto por `test/chronic_injuries_test.dart` (4 tests), incluido uno que
compara 60 carreras sanas contra 60 con tres lesiones graves.

### Rivalidades: el bonus de la revancha no lo cobraba nadie

`rivalMatchPurseBonus` devolvía +15% por rematch y +25% por trilogía, y
**ninguna línea del proyecto lo llamaba**. La promotora anunciaba en el feed
que la revancha era un evento y pagaba exactamente la misma bolsa.

Además las rivalidades no aparecían en **ninguna** pantalla: existían solo
para subir el rating de prensa por dentro. Te ofrecían al tipo que te ganó
hace dos años y no había forma de saberlo.

- El bonus se aplica ya a la bolsa de la oferta, con aviso en el feed.
- La tarjeta de oferta marca `⚔️ CUENTA PENDIENTE`, `🔁 REMATCH — bolsa +15%`
  o `⚔️ TRILOGÍA — bolsa +25%`.

`test/rivalries_test.dart` (5 tests). El último es el que faltaba: compara 40
carteleras de revanchas contra 40 de desconocidos y exige que paguen más.

### Se completa el guardado

Además de la pelea firmada, ahora se guardan `currentOffer` y
`currentLeagueOffer`. Perderlos era menos grave —se regeneran— pero ver
desaparecer el contrato que ibas a firmar por cerrar la app no tiene ninguna
explicación para quien juega.

**122 tests en verde** (3 pasadas). `flutter analyze`: 0 errores. Cero
overflows recorriendo las seis pestañas en el emulador.

---

## El corte de peso: el peor sistema que había en el juego

Estaba roto de las **dos maneras posibles a la vez**, y era el único menú del
juego donde ninguna opción hacía lo que decía.

### El premio no existía

`fightStatMultiplier` se escribía en cuatro sitios y **no lo leía nadie**. El
corte agresivo prometía *"eres un monstruo gigante para esta división"* (+15%)
y no hacía absolutamente nada. Lo mismo el +5% de no cortar y el −10% del
corte agónico.

### El castigo era permanente

El corte agresivo restaba **30 de cardio y 20 de barbilla al stat BASE**, sin
restaurarlos jamás. Dos cortes extremos dejaban a un peleador de 70 de cardio
en 10 **para el resto de su carrera**. El pesaje añadía otro −2/−2 permanente
con el texto *"temporalmente reducidos"*.

Es decir: un menú de tres opciones donde las tres eran castigo puro, y la del
medio podía terminarte la carrera sin que el juego te avisara de nada.

### Cómo queda

El corte modifica al peleador **solo para el combate que viene** y se revierte
al terminarlo (en los tres caminos: profesional, amateur y KOTS). Se guarda lo
realmente aplicado, ya recortado por los topes, para poder devolverlo exacto.

| Opción | Ventaja | Precio |
|---|---|---|
| Corte normal | — | Nada. Con poca disciplina, riesgo de llegar mermado |
| Corte agresivo | +6 potencia, +5 golpeo | −18 cardio, −10 barbilla (solo hoy) |
| No cortar | +8 potencia, +6 golpeo | −30% de la bolsa |

El nutricionista reduce el desgaste, no el premio. Los textos del diálogo
dicen ya las cifras reales en vez de adjetivos.

`test/weight_cut_test.dart` (6 tests), incluido uno que encadena **diez cortes
extremos** y exige que el peleador siga entero — con el bug viejo acababa con
el cardio en 1.

### Dos tests intermitentes, uno provocado por mí

Salieron al repetir la suite doce veces:

- **`weight_cut_test`**: mi propio test exigía que los stats volvieran
  *exactamente* a como estaban. Ganar la pelea reparte experiencia y los sube
  por su cuenta, así que fallaba de vez en cuando. Ahora exige lo que importa:
  que no acabes **por debajo** de como empezaste.
- **`progression_test` (el fisioterapeuta)**: test antiguo que rompí sin
  querer. Su helper acumula lesiones crónicas a lo largo de 9.000 muestras, y
  como las crónicas ahora suben el riesgo hasta un 90%, ese ruido tapaba los
  2,7 puntos que aporta el fisio. El helper limpia las crónicas en cada
  muestra: ahí se mide el staff, no el desgaste.

**128 tests en verde, 10 pasadas seguidas.** `flutter analyze`: 0 errores.

---

## Renombrado completo por derechos

Se han cambiado **todos** los nombres que identificaban a personas reales o a
marcas ajenas. Criterio: conservar el **origen** (ruso, brasileño, georgiano,
japonés, coreano, maorí, senegalés…) y el **ritmo** del nombre (sílabas, si
lleva dos apellidos, si es compuesto), y cambiar nombre y apellido lo bastante
como para que no sea el nombre de nadie.

Nada de recortar letras: eso ni protege ni queda bien. De hecho los cinco
nombres que llevaban toda la sesión pendientes en el ligero de la AKO —
`Kamar Usmany`, `Modib Maig`, `Salif Dio`, `Abas Baro`, `Mamadu Sako` — venían
justo de haberlo hecho así, y se leían como datos corruptos. Ahora son nombres
completos y verosímiles de África occidental.

### Peleadores

**2.401 renombrados, en las 19 ligas, sin dejar uno.** Verificado por script
contra una copia del fichero original:

| Liga | Peleadores | | Liga | Peleadores |
|---|---|---|---|---|
| UFA | 267 | | RIZIN | 139 |
| PFL | 253 | | OKT | 113 |
| KOC | 238 | | M1 | 94 |
| ACA | 205 | | SHO | 73 |
| WOW | 199 | | SFC / GC | 62 / 62 |
| AFL | 186 | | DWCS | 58 |
| ONE | 147 | | RISING | 53 |
| AMC | 143 | | CW / AKO / ABYSS | 43 / 33 / 33 |

**0 nombres originales. 0 duplicados. 2.401 peleadores, los mismos que había.**

Los apodos se han cambiado cuando eran marca ajena (Hulk, Superman, Joker,
Robocop, Terminator, Tarzan, Skeletor, Kratos, He-Man, Black Panther, Iron Man,
Jedi, The Flash, Wreck-It Ralph, Junkyard Dog, Mr. Perfect, Sting, Frankenstein,
Lightyear, Sagat, Stifler, Drake, Boogeyman, The Marvel) o cuando identificaban
a la persona tanto como el nombre (Poatan, The Last Stylebender, The Notorious,
The Eagle, Wonderboy, Stun Gun, The Last Emperor, Shogun, De La Hoya, Einstein,
Cassius, Violent Bob Ross, Vanderlei). Los genéricos se quedan.

### Promotoras

| Antes | Ahora | Acrónimo |
|---|---|---|
| UFC — Ultimate Fighting Championship | **Ultimate Fighting Association** | UFA |
| PFL — Professional Fighters League | **Pro Fighters Championship** | PFC |
| ONE Championship | **ONI Championship** | ONI |
| Rizin FF | **Rizen FF** | RIZ |
| KSW | **KSV Fight Night** | KSV |
| Absolute Championship Akhmat | **Absolute Championship League** | ACL |
| Cage Warriors | **Cage Warlords** | CWL |
| AMC Fight Nights | **AMK Fight Nights** | AMK |
| M-1 Global | **M-2 Global** | M2 |
| Oktagon MMA | **Oktagen MMA** | OKT |
| Road FC | **Road Fight Club** | RFC |
| DEEP | **DEPTH FC** | DPT |
| Shooto | **Shoto Pro** | SHO |
| Combate Global | **Combate Continental** | CBC |
| African Knockout | **Afrika Knockout League** | AKL |
| WOW FC — Way of Warriors | **Way of Warlords FC** | WOW |
| Dana White Contender Series | **Dan Whitmore Contender Series** | DWC |
| IMMAF World Amateur Championship | **IMAF World Amateur Championship** | IMAF |

**Modelo PES.** Hubo dos pasadas anteriores que se descartaron. La primera usó
nombres demasiado libres; la segunda, a petición del usuario, buscó las mismas
iniciales ("Ultimate Fighting Association", "KSV Fight Night"). Buscando qué
hace de verdad la industria sin licencia apareció el dato que decidió el
asunto: **nadie usa variaciones ortográficas**. En PES, el Manchester United
es "Man Red", el Everton es "Merseyside Red" y la Juventus es "Piemonte
Calcio" — nombres **geográficos o descriptivos**, no "Manchester Untied".
FIFA y PES llevan nombres reales de futbolistas solo porque pagan la licencia
de FIFPro.

Así que las promotoras pasan a nombrarse por ciudad, región o función, que es
el patrón que sí resiste. Los 2.401 peleadores se quedan como estaban: los
detectores automáticos de las tiendas buscan marcas, no personas, y el nombre
de la promotora es lo que dispara el aviso.

Los `leagueTag` de la base **no se tocan**: son identificadores internos que
nunca se muestran (el jugador ve el *nombre* de la liga), y hay un mapa de
alias que los traduce. Cambiar 2.401 etiquetas no aportaría nada y sí podría
romper el emparejamiento.

### Lo demás

- **Jueces**: Adalaide Byrd, Dave Moretti y Glenn Trowbridge son jueces reales
  de la comisión de Nevada → Adelaide Bird, Dave Moretto, Glenn Trowley.
- **Árbitros**: Marc Goddard (real) y Herb Martinez (calcaba a Herb Dean) →
  Mark Goddens y Hank Marrero.
- **Gimnasios**: Tiger Muay Thai, Nova União, American Top Team, Tristar,
  AKA, Jackson-Wink y XTREME COUTURE → Tiger Camp Phuket, Nova Guardia,
  Atlantic Elite Team, Northstar, AKC, Desert Mind y APEX FIGHT LAB. También
  Titan FC Gym → Coloso Fight Gym.
- **Coaches**: Rodolfo Vieira (campeón mundial real) → Rodolfo Vilela;
  Buakaw Jr. → Buakhem Jr. Se quita la mención a Firas Zahabi.
- **Textos**: tutorial, descripciones de agentes, noticias del feed, logros y
  el evento del mánager. Fuera "Dana White", "la UFC", "IMMAF" y el
  patrocinio "UFC Gym Official" (→ "Alliance Gym Oficial").
- **Patrocinios (120) y esparrings**: ya eran inventados, no se tocan.

### Un desborde que destapó el cambio

Renombrar la liga mayor de `UFC` (3 letras) a `Ultimate Fight Alliance` (23)
sacó un `RenderFlex overflowed by 106 pixels` en BIZZ: el nombre de la liga
estaba en un `Row` **sin `Expanded`**. Es exactamente la lección que ya estaba
escrita en la cabecera de `overflow_test.dart`. Corregido.

**128 tests en verde. `flutter analyze`: 0 errores. 0 desbordes.**

### Aviso honesto sobre el alcance

Cambiar una letra protege menos de lo que parece: con deportistas reales el
riesgo no es la marca sino el derecho de imagen, y un nombre casi idéntico
sigue identificando a una persona concreta. Aquí se ha buscado el equilibrio
que pidió el usuario —reconocible pero no de nadie—, apoyándose en el origen
y la sonoridad más que en la ortografía. No es asesoramiento legal.

### Un fallo que casi vacía dos ligas

Al cambiar los acrónimos, el reemplazo tocó por error el **contenido** del
mapa `tagAliases`, no solo sus claves: `DPT` (antes ABYSS) se quedó sin la
etiqueta `ABYSS` y `RFC` (antes SFC) sin la suya. Esas dos promotoras habrían
salido con el roster vacío y habrían emparejado contra peleadores genéricos
sin que nadie lo notara.

`test/league_rosters_test.dart` (2 tests) recorre **todas** las promotoras y
exige que cada una tenga peleadores propios y cubra al menos dos divisiones.

**130 tests en verde** (3 pasadas). `flutter analyze`: 0 errores.

### El test de rosters se ganó el sueldo

Al cambiar los acrónimos por tercera vez, `VFA` (la liga mayor) quedó fuera
del mapa de alias, que seguía esperando `UFA`. La promotora principal del
juego se habría quedado **sin un solo peleador** y habría emparejado contra
rivales genéricos. `league_rosters_test.dart` lo cazó en la primera pasada.

También se eliminó `leagueFighterNames`: un mapa de 40 líneas, siempre vacío,
que **no leía ni escribía nadie** y solo servía para que los barridos de marca
siguieran encontrando "PFL", "KSW" y "DWCS" en el código.

**130 tests en verde, 15 pasadas seguidas.** `flutter analyze`: 0 errores.

---

## Editor de nombres — el modelo de World of Mixed Martial Arts

Buscando qué hacen los juegos de MMA sin licencia apareció la respuesta que
resuelve la tensión entre "que se reconozca" y "que no dé problemas":

- **WMMA5** (Grey Dog Software), el simulador de mánager de MMA más
  respetado del género, se publica con un **mundo 100% ficticio** —peleadores
  y promotoras inventados— y trae un **editor completo**. La comunidad hace
  los mods con los datos reales, en su propia máquina.
- **MMA Manager 2** también es ficticio.
- **EA Sports UFC** lleva nombres reales porque **paga la licencia**.
- No hay ningún juego de MMA comercial que use nombres parecidos a los reales.

Es decir: el desarrollador publica limpio, y quien juega pone lo que quiera
en su móvil.

### Cómo queda implementado

`lib/name_overrides.dart` — un mapa `original → nombre elegido`, guardado en
`SharedPreferences` con **clave propia**. Vive fuera de la partida: sobrevive
a empezar una carrera nueva y a borrar el guardado. Un JSON corrupto no
impide arrancar.

Se aplica en dos puntos y el resto del juego no se entera de que existe:

- `aplicarALigas()` en `main()`, antes de pintar nada.
- `aplicarAPeleadores()` sobre la salida de `generateDatabase()`, antes de
  que el Manager reparta los rosters.

La clave del mapa es siempre el nombre **original**, no el ya renombrado. Sin
eso, la segunda pasada perdería la referencia y el renombrado sería
irreversible; hay un test que lo fija.

`lib/name_editor_screen.dart` — pantalla en Ajustes con dos pestañas
(promotoras y peleadores), buscador, marca visual de lo cambiado, deshacer
individual dejando el campo vacío y un "restaurar todo". La búsqueda de
peleadores pide dos letras y corta a 60 resultados: son 2.401 y no tiene
sentido pintarlos todos.

`test/name_overrides_test.dart` (8 tests), incluidos los dos que de verdad
importan: que los renombrados **sobrevivan a borrar la partida** y que
aplicarlos varias veces no rompa la referencia al original.

### De paso, un test intermitente

`league_progression_test` volvió a fallar una vez de cada veinte. Ya lo habían
subido de 120 a 300 muestras por lo mismo, pero con una tasa real cercana al
18% y el umbral en el 15%, 300 seguían dejando margen al ruido. Con 900 la
desviación se reduce a la mitad. Ocho pasadas seguidas en verde.

**138 tests en verde.** `flutter analyze`: 0 errores. APK construido.

---

## Traducción — fase 1: arquitectura e interfaz

### Lo que había

El juego ofrecía **ocho idiomas** en Ajustes y estaba traducido al **2%**:

- **Dos** diccionarios distintos. `lib/app_lang.dart` tenía 35 claves y **no lo
  importaba nadie**; `main.dart` llevaba una copia con otras 52. Entre los dos,
  ~70 claves frente a **3.752 cadenas visibles**.
- Solo **14 llamadas a `t()`** en todo el proyecto. Elegir *English* dejaba el
  juego en español salvo cuatro etiquetas.
- **El idioma no se guardaba.** `setLang()` cambiaba una variable en memoria:
  al cerrar la app volvía a español.

Es el mismo patrón que ya había aparecido con `fightStatMultiplier`, las
lesiones crónicas y el bonus de rivalidad: una función visible que no hace lo
que dice.

### Lo que hay ahora

- **Un solo sistema**, en `app_lang.dart`. Se fundieron los dos diccionarios
  (65 claves únicas) y `main.dart` pasó a importarlo en vez de duplicarlo.
- **El idioma se guarda** en `SharedPreferences` y se carga en `main()` antes
  de pintar nada. Un código inválido se ignora en vez de romper.
- **217 claves** traducidas a los 8 idiomas: es, en, fr, de, pt, ja, ko, ru.
- De **155 cadenas de interfaz sin traducir a 8**, y esas ocho son
  deliberadas: "MMA MANAGER", "MMA Lux", "COMBAT OS", "Indie Dev", los números
  de versión y el peleador de ejemplo. Son marca y rótulos de estilo;
  traducirlos sería como traducir el logo.

### Dos trampas del camino

- **`const` + `t()` no compilan juntos.** Sustituir un literal por una llamada
  a función rompe cualquier `const Text(...)`, y también el `const` del widget
  PADRE que lo envuelve. Hicieron falta dos pasadas: una para el constructor
  directo y otra con emparejado real de paréntesis para los contenedores.
- **Cinco mensajes estaban partidos en varios literales pegados** (`'a' 'b'`,
  concatenación implícita de Dart). Sustituir solo el primer trozo dejaba la
  cola en español *y* no compilaba. Se convirtieron en clave + cola, ambas
  traducidas.

`test/i18n_test.dart` (8 tests): que ninguna clave se quede coja en algún
idioma, que el idioma persista al reiniciar, que el diccionario no encoja de
217, y que una clave inexistente se vea en pantalla en vez de dejar un hueco.

### Lo que falta

La interfaz está hecha. Queda la **prosa**, que es el grueso:

| Bloque | Cadenas |
|---|---|
| `manager.dart` — noticias del feed | ~1.000 |
| `random_events.dart` — los 128 eventos | ~715 |
| `fight_engine.dart` — narración del combate | ~411 |

Son ~2.100 cadenas de texto literario. Se traducen aparte, y con más cuidado:
no es lo mismo una etiqueta de botón que la narración de un nocaut.

**146 tests en verde** (3 pasadas). `flutter analyze`: 0 errores. APK construido.

---

## Traducción — fase 2: la prosa (mecanismo montado, primer bloque hecho)

### El número real

Medida la prosa que queda tras la interfaz:

| Bloque | Frases | Con interpolación |
|---|---|---|
| `manager.dart` — noticias del feed | 802 | 19% |
| `random_events.dart` — los 128 eventos | 686 | 10% |
| `fight_engine.dart` — narración del combate | 449 | 58% |
| **Total** | **1.937** | |

En ocho idiomas son **~15.500 frases**, del orden de **230.000 palabras**. Es
el volumen de tres novelas: no es trabajo de una sesión ni de veinte.

### El problema técnico, resuelto

El 58% de la narración lleva interpolación de Dart (`"$at pega a $def"`). Al
mover esas frases a un diccionario **la interpolación deja de funcionar**:
`$at` se resuelve donde está escrito el literal, y estas viven en un mapa.

Solución: huecos con llaves y sustitución en tiempo de ejecución.

- `tf(clave, {'at': 'X'})` en `app_lang.dart` para frases sueltas.
- `lib/narrativa.dart` para la narración, que se traduce **lista a lista** en
  vez de frase a frase: el motor pide "las frases de golpe a la cabeza" y
  recibe las del idioma activo. Cada idioma puede tener más o menos variantes
  sin que nada se rompa, y añadir una no obliga a tocar las otras siete.
- Si a un idioma le falta una lista, cae a español en vez de quedarse mudo.

`test/narrativa_test.dart` (7 tests) vigila lo que de verdad se rompe: que
ninguna lista se quede sin idioma, que **toda frase nombre al atacante**, y
que al rellenar no quede ningún `{hueco}` suelto — una traducción que se deje
un `{at}` por el camino deja la frase coja y eso no se ve hasta jugar.

### Hecho en este bloque

Dos listas completas en los ocho idiomas: golpe único a la cabeza (8 frases)
y golpe al cuerpo (4). Enganchadas al motor y funcionando: cambiar de idioma
cambia la narración del combate.

Quedan las demás listas del motor, los 128 eventos y las noticias.

**153 tests en verde** (3 pasadas). `flutter analyze`: 0 errores.

---

## Traducción reducida a tres idiomas

Con la prosa medida en 1.937 frases, ocho idiomas eran ~15.500 frases y unas
230.000 palabras: el volumen de tres novelas. Se reduce a **español, inglés y
portugués**, que deja el trabajo en 3.874 frases — alcanzable — y cubre la
mayor parte del mercado.

Las traducciones de interfaz ya escritas a fr, de, ja, ko y ru **no se
borran**: siguen en el diccionario y no estorban. Simplemente dejan de
ofrecerse en Ajustes hasta que su prosa esté hecha. Reactivar una es añadirla
a `kIdiomas` y al selector.

Ofrecer un idioma a medias es peor que no ofrecerlo: el jugador se encuentra
media pantalla en su idioma y media en español.

### Narración traducida hasta ahora

`lib/narrativa.dart`, en los tres idiomas:

| Lista | Frases |
|---|---|
| Golpe a la cabeza | 8 |
| Golpe al cuerpo | 4 |
| Nocaut | 25 |

Las tres enganchadas al motor. Quedan 169 frases de narración, los 128
eventos y las noticias del feed.

### Un test mío que estaba mal planteado

`economy_test` exigía que un peleador que **no pelea nunca** siguiera solvente
tras 33 meses. Ni es cierto ni debería serlo: sin bolsas los gastos fijos te
hunden, y está bien que así sea. Encima parpadeaba, porque el resultado
dependía de cuántos patrocinios entraran por azar — y alargar la simulación lo
empeoró, al sumar más meses de gastos.

Reescrito para medir lo que de verdad importa: **firmar patrocinios deja mejor
saldo que rechazarlos**, comparando 12 carreras de cada. Eso mide el sistema y
no la suerte. Diez pasadas seguidas en verde.

**153 tests en verde** (5 pasadas). `flutter analyze`: 0 errores. APK construido.

### Narración de combate — 13 listas traducidas

En `lib/narrativa.dart`, en español, inglés y portugués:

| Lista | Frases | | Lista | Frases |
|---|---|---|---|---|
| Nocaut | 25 | | Espalda tomada | 8 |
| Combinaciones | 20 | | Golpe a la cabeza | 8 |
| Derribos | 15 | | Golpe al cuerpo | 4 |
| Patadas bajas | 15 | | Zonas de corte | 5 |
| Público a favor | 16 | | Montada | 12 |
| Advertencias del árbitro | 11 | | Guardia | 10 |
| Público en contra | 10 | | | |

**159 frases × 3 idiomas.** Todas enganchadas al motor: cambiar de idioma
cambia de verdad lo que se lee durante el combate.

Quedan 60 frases en el motor: `missEvents` (40) y `clinchEvents` (20).

### Dos residuos del renombrado, cazados aquí

Las advertencias del árbitro seguían citando a **Marc Goddard** y **Herb
Dean** — árbitros reales. Se habían renombrado los objetos `Referee` pero no
estas frases sueltas del motor, y el barrido de marcas no las vio porque
buscaba nombres de promotoras. Ya no queda ningún nombre real en `lib/`.

También iba sin tilde "pomulo" y "no hay accion".

**153 tests en verde.** `flutter analyze`: 0 errores. APK construido.

### Narración de combate: COMPLETA

`lib/fight_engine.dart` ya no tiene **ni una sola frase suelta**. Las 15 listas
están en `lib/narrativa.dart` traducidas a español, inglés y portugués y
enganchadas al motor.

Las dos últimas, y las más largas: **intercambios sin daño** (40 frases — la
que más se lee, porque cubre los minutos en los que no pasa nada decisivo) y
**clinch** (20).

De paso se arreglaron erratas del texto original que llevaban ahí desde el
principio: "telgrafiado", "piroetea", "pomulo", y dos palabras inglesas
sueltas en mitad de frases en español ("ducks", "grimace").

**153 tests en verde** (3 pasadas). `flutter analyze`: 0 errores. APK construido.

### Eventos — mecanismo montado y validado

`lib/eventos_texto.dart`. A diferencia de la narración, los eventos se guardan
**por bloques de cuatro** —título, descripción y las dos opciones— en vez de
con una clave por cadena. Motivo: las cuatro se ven juntas en la misma
tarjeta, y traducirlas por separado lleva al error típico de dejar el título
en inglés con la descripción en español. Guardándolas en bloque, o está el
evento entero o no está, y el test lo exige.

Las notas de consecuencia van en un mapa aparte (`notaEv`) porque no siempre
hay dos: algunos eventos ramifican según el dinero o el estado del peleador.

`test/eventos_texto_test.dart` (6 tests) exige que **las cuatro cadenas
cambien** al cambiar de idioma, no solo el título.

Dos eventos convertidos como prueba del mecanismo. Quedan 126.

**159 tests en verde** (3 pasadas). `flutter analyze`: 0 errores.

## El motor favorecía al jugador

Aviso del jugador: ganaba a rivales muy superiores y había demasiadas
finalizaciones. Tenía razón, y la causa era exactamente la que sospechaba.

El peleador A que recibe `playNextMinute` es SIEMPRE el del jugador y el B
siempre el rival. Había tres sitios con código duplicado para cada lado que se
habían ido desincronizando, y los tres caían del mismo lado:

1. **La recuperación entre asaltos.** A recuperaba +25 de aguante fijo; B, una
   cantidad sacada de su ranking: +12 si no estaba clasificado. Como el
   aguante multiplica el golpeo, la iniciativa, el daño y la resistencia al
   KO, la ventaja se acumulaba asalto a asalto. **Medido en 500 peleas entre
   dos peleadores idénticos de 70: el jugador ganaba el 70% y terminaba con 94
   de aguante contra 80.** Igualando solo esto: 50/50 exacto.
2. **El recuento de golpes de pie.** El mismo combo sumaba `numStrikes - 1`
   golpes significativos si lo lanzaba A y `numStrikes - 2` si lo lanzaba B.
3. **El castigo en el suelo.** 9-13 significativos desde arriba si era A, 5-8
   si era B. Casi el doble.

Los dos últimos inflaban la hoja de estadísticas del jugador y sus tarjetas.

### La curva que había debajo

Al quitar la ventaja apareció el problema contrario: la curva era tan empinada
que **cinco puntos de diferencia valían 72-28 y diez puntos 86-14**. En UFA los
peleadores están entre 79 y 91, así que con esa curva el ranking sería una losa.

Cuatro amplificadores, en orden de importancia:

- **El momentum no decaía nunca.** El que encadenaba unos intercambios lo
  dejaba clavado en el tope el resto de la pelea. Como el bono de iniciativa
  es de ±7% sobre unos 72 puntos, eso valía ~10 puntos de nivel: más que la
  diferencia real entre los dos. Y se retroalimentaba solo. Ahora decae al 82%
  por intercambio.
- **La iniciativa** se la lleva entera uno de los dos cada minuto. Ruido de 28
  a 55: el peor pasa de llevar el ritmo 1 de cada 5 minutos a 1 de cada 3.
- **El acierto** (`hitChance`) multiplicaba la diferencia por 2,0. A 1,1.
- **La limpieza del golpe** castigaba dos veces al peor: conectaba menos y
  encima pegaba la mitad. Suelo de 0,55 a 0,72.

Y un quinto en las tarjetas: el margen de error de cada juez era proporcional
a la diferencia de la ronda, así que **una ronda ganada por dos golpes se la
llevaban los tres jueces por unanimidad**. Ahora tiene un suelo fijo de ±28 y
las rondas apretadas se reparten, como en la realidad.

### Sumisiones

Era un umbral fijo —tapeabas si `subAtk` superaba a `subDef` por 15— sobre una
escala donde la diferencia de nivel sola ya vale 50. Contra un rival muy
inferior no fallaba ni un intento: **el 88% de las peleas entre un 40 y un 90
acababan en sumisión**. Ahora es probabilidad con techo del 40% por intento.

### Esquina y árbitro: estaban muertos

`manager.currentCorner` y `manager.assignedReferee` existían y nunca se pasaban
al motor. El jugador podía pagar 12.000 por la mejor esquina del mundo sin
efecto alguno, y el árbitro se sorteaba para nada.

Al conectarlos apareció que el estilo del árbitro estaba sin calibrar: el
justiciero paraba en CUALQUIER derribo y el permisivo no paraba nunca. Medido:
**53% de KO con uno y 1% con el otro** — el sorteo pesaba más que los dos
peleadores juntos. Ahora mueve el umbral de parada unos puntos: 33% / 18% / 9%.

### Cómo queda

| A vs B | gana A | KO | SUB | DEC |
|--------|--------|----|-----|-----|
| 70-70  | 50%    | 17%| 14% | 70% |
| 70-75  | 33%    | 18%| 13% | 69% |
| 70-80  | 16%    | 20%| 14% | 66% |
| 70-85  |  9%    | 22%| 20% | 58% |
| 90-65  | >85%   | —  | —   | —   |

Referencia real: un underdog de +300 gana una de cada cuatro; uno de +600, una
de cada ocho. La esquina cara da unos 5 puntos de ventaja.

`test/fight_symmetry_test.dart` (6 tests) enfrenta clones y exige 50/50, mismo
aguante final y mismas estadísticas de golpeo, más las dos cotas de la curva.

**165 tests en verde** (4 pasadas seguidas). `flutter analyze`: 0 errores.

Dos tests de `scoring_test.dart` se recalibraron porque el criterio de los
jueces cambió a propósito, no porque molestaran: queda anotado en el propio
test por qué y contra qué medición.

## Que decida el plan de pelea y las stats, no la suerte

Aviso del jugador tras el arreglo anterior: bien quitar la ventaja oculta,
pero un combate igualado no puede decidirse a los dados. Tenía razón otra vez,
y al medirlo aparecieron dos agujeros grandes.

### Solo había una respuesta correcta

Matriz de planes de pelea entre dos peleadores idénticos (% que gana la fila):

```
              equilib.  buscarKO  derribo  distancia
equilibrado      49%      64%       61%      40%
buscar KO        41%      48%       49%      28%
derribo          43%      50%       49%      33%
mantener dist.   65%      71%       69%      44%
```

Mantener distancia le ganaba a todo y todo perdía contra ella. No era una
decisión: era el botón correcto. Cobraba tres veces —la mejor defensa de pie,
**+10 a la defensa del derribo** y puntos de presión en la tarjeta.

Ahora el triángulo se cierra: mantener distancia gana al que busca el KO (lo
contragolpea), buscar el derribo gana al que mantiene distancia (el que pelea
hacia atrás lleva el peso atrás y no puede plantarse a hacer el sprawl), y
buscar el KO gana al que busca el derribo (lo espera al cambiar de nivel).
Equilibrado no gana ni pierde por plan: es la apuesta segura. Y el que
mantiene distancia ya no cobra presión, porque las Reglas Unificadas hablan de
agresividad **efectiva**.

Medias finales: equilibrado 52%, distancia 50%, buscar KO 48%, derribo 47%.

### Las stats no se expresaban

Subiendo +12 puntos sobre un clon: golpeo 74%, lucha 66%... pero **pegada 46%,
mandíbula 51%, defensa de derribo 47% e IQ 55%**. Ruido.

La causa era estructural: las tarjetas se decidían por RECUENTO de golpes
—volumen 1,55 contra daño 0,55— y las decisiones son el 70% de las peleas. Con
eso, todo lo que no fuera acumular golpes daba igual. El comentario del código
ya decía "daño primero, volumen después"; los números decían lo contrario.

Cuatro arreglos:

- **Daño 1,30 y volumen 1,25** (antes 0,55 y 1,55). El derribo sube a 9,0 y el
  control a 0,45 a la vez, o poner el daño por delante habría hundido de
  rebote al luchador.
- **El techo de daño por combo** iba de 6 a 20, y el daño medio a pegada 75 ya
  era 16,8: recortaba la mitad de los golpes. Ahora va de 4 a 30.
- **La probabilidad de derribo saturaba en su tope** en cualquier golpe limpio
  a la cabeza. Una fórmula saturada ignora todo lo que lleva dentro, que es
  justo la pegada y la mandíbula. Multiplicador 3,95 → 2,60, techo 55 → 88.
- **El IQ** entra ahora en el acierto además de en la iniciativa: ver el hueco
  y no estar donde va el golpe.

Y la mandíbula cuenta también para aguantar lúcido tras un derribo, que es lo
que decide si el árbitro para.

### Cuarta asimetría A/B

El chequeo médico de fin de asalto revisaba **siempre a A primero**, y A es
siempre el jugador. En las guerras en las que los dos acaban destrozados, al
jugador le paraban la pelea antes de mirar al rival. Se veía en la matriz: dos
peleadores idénticos saliendo los dos a por el KO daban 45%-55%. Ahora se mira
primero al que peor está y, a igualdad, decide el azar.

Comprobado con 4.000 peleas entre clones: desvío del 1,0% en golpes
significativos, 0,4% en aguante final, 50,8% de victorias. Simétrico.

### Cómo queda, y con quién importa cada stat

| +12 sobre un clon | gana |
|---|---|
| golpeo | 67% |
| **IQ de combate** | **68%** (era 55%) |
| lucha | 62% |

Pero lo interesante es que ahora dependen del rival:

| | contra pegador (92) | contra luchador (92) |
|---|---|---|
| sin nada especial | 43% | 46% |
| +12 mandíbula | 45% | — |
| +24 mandíbula | 53% | — |
| +12 def. derribo | — | 55% |
| +24 def. derribo | — | 59% |

La mandíbula es la respuesta a un pegador y no sirve contra un luchador; la
defensa de derribo al revés. De ahí salen las peleas distintas entre dos
peleadores del mismo nivel general.

### La curva, medida con peleadores reales

Los clones sintéticos suben todas las stats a la vez y exageran. Con parejas
reales de UFA:

| diferencia de nivel | gana el peor |
|---|---|
| 0-2 puntos | 43% |
| 3-5 | 31% |
| 6-9 | 20% |
| 10-14 | 10% |

Equivale a un underdog de +250 a +900. Y el reparto de finalizaciones a 15
puntos de diferencia queda en KO 32% / SUB 22% / DEC 46%, contra el 33/20/47
real de la UFC.

Empates 0,80% (real <1%), rondas 10-8 al 5,4% (real 4-5%), 10-10 al 0,08%.

`test/gameplan_test.dart` (7 tests). **172 tests en verde** (6 pasadas
seguidas). `flutter analyze`: 0 errores.

Nota metodológica: tres tests nuevos fallaron por umbrales demasiado apretados
para su tamaño de muestra, no por el motor. Cada uno lleva anotado el valor
real medido y por qué el margen es el que es.

## Ruido, no suerte

Tercer aviso del jugador, y el más fino de los tres: que dependa de todas las
stats, y que la varianza sea ruido y no suerte. Tenía razón en las dos cosas.

### La varianza estaba en dados

Para aplanar la curva de dificultad se había subido el ruido en el acierto (14
→ 20), en la iniciativa (28 → 55) y en el criterio de los jueces (±1,5 → ±28).
Funcionaba, pero producía justo lo contrario de una pelea: el mismo peleador
brillante un minuto y perdido al siguiente. Y repartía la varianza por igual
entre todos, cuando la inconsistencia es precisamente lo que separa a un
veterano metódico de un chaval salvaje.

Ahora cada peleador tira **una sola vez al empezar** y esa noche le dura los
cinco asaltos: afecta al golpeo, a la defensa, a la lucha, a las sumisiones,
al clinch y a la pegada. Los dados por minuto se bajaron a cambio (acierto a
14, iniciativa a 40, derribos 42 → 34, sumisiones 45 → 38, clinch 38 → 32).

La amplitud sale de `Fighter.consistency`, que combina disciplina, peleas
disputadas y edad:

| perfil | consistencia | se aleja de su nivel |
|---|---|---|
| veterano metódico (disc 94, 32 peleas, 32 años) | 0,93 | ±2% |
| profesional del montón (disc 60, 12 peleas) | 0,57 | ±11% |
| chaval salvaje (disc 28, 3 peleas, 22 años) | 0,26 | ±19% |

El errático da la campanada un 23% más a menudo (10,2% → 12,5% contra un rival
diez puntos mejor) y desaprovecha más las ventajas (89,4% → 88,1%). No es una
lotería: es una diferencia legible, que se puede scoutear en el rival y
entrenar en el propio subiendo disciplina.

`FightEngine.notaDeForma` expone cómo ha salido cada uno para que el narrador
pueda contarlo: "inspirado", "en su nivel", "no ha salido".

### Las stats que el motor no miraba

Contadas las apariciones en `fight_engine.dart`: `discipline` 0, `winStreak`
0, `injuryProneness` 0. `age` daba 43 coincidencias que resultaron ser todas
la palabra "d**age**".

- **discipline** entra por `consistency`: es la stat que decide si eres fiable.
- **injuryProneness** decide quién se abre. Era un 25% fijo para todo el
  mundo. Ojo: en este proyecto funciona como RESISTENCIA —a más número, piel
  más dura— tal y como la usa el manager. Medido: piel 40 → 0,35 cortes por
  pelea, piel 95 → 0,14.
- **age** quita gasolina, no técnica. La técnica que se pierde con los años ya
  la descuenta `applyAgeDecline` sobre las stats, así que penalizarla otra vez
  en el motor sería contar dos veces lo mismo. Lo que se toca es la
  recuperación en el taburete, que además es el único eje que tienen los
  rivales de la base de datos, cuyas stats son una foto fija.

| edad | aguante al final | gana contra uno de 27 |
|---|---|---|
| 27 | 93 | 51% |
| 34 | 92 | 47% |
| 38 | 85 | 42% |
| 42 | 81 | 38% |

### Efecto de rebote y cómo se arregló

Quitar dados bajó las finalizaciones: parte del drama salía de la cola de esos
dados. En UFA los KO cayeron del 18% al 12%. La solución no era devolver los
dados —eso es justo lo que se quería quitar— sino subir el canal que SÍ
depende de los peleadores: el multiplicador del derribo (2,60 → 3,15) y la
base de la sumisión (16 → 19), donde mandan la pegada y la mandíbula.
Restaurado a KO 17% y SUB 10%.

### Cómo queda, con peleadores reales de UFA

| diferencia de nivel | gana el peor | KO | SUB | DEC |
|---|---|---|---|---|
| 0-2 puntos | 41% | 17% | 10% | 74% |
| 3-5 | 29% | 15% | 10% | 75% |
| 6-9 | 17% | 15% | 12% | 73% |
| 10-14 | 8% | 19% | 19% | 61% |

Simetría comprobada con 2.500 peleas entre clones: 50,8%.

`test/fighter_variance_test.dart` (5 tests). **177 tests en verde** (6 pasadas
seguidas). `flutter analyze`: 0 errores.

Nota metodológica: dos tests de `gameplan_test.dart` fallaban de forma
intermitente y la causa NO era el umbral. Sus peleadores se creaban sin
historial, así que `consistency` les salía baja y la forma de la noche metía
un ±14% que tapaba justo el efecto de la stat que querían medir. Se les dio
historial para controlar esa variable; la forma se prueba aparte.

## Eventos: las 128 tarjetas traducidas

Retomada la traducción donde estaba (2 de 128). Ahora están **las 128**, en
español, inglés y portugués: 131 bloques en total, porque dos eventos cambian
la descripción según una condición y necesitan una variante por rama.

### Lo que hizo falta montar

- **Huecos con `{clave}`.** Varios eventos llevan dentro una cantidad, una
  ciudad o una racha de derrotas. En el código original eso era interpolación
  de Dart (`$cash`, `$ciudad`, `${m.currentLoseStreak}`), y la interpolación se
  resuelve donde está escrita la cadena: al mover el texto al fichero de
  traducciones se habría quedado literalmente en `$cash`. Ahora van marcados y
  se rellenan al pedir el evento.
- **Indentación variable.** Los eventos con variables locales viven dentro de
  un cuerpo de lambda y van dos espacios más a la izquierda. El conversor
  detecta la sangría que haya y la respeta.
- **Títulos con interpolación de verdad.** En el fuente, `$ciudad` va sin
  barra de escape y `\$1.800` con ella. El buscador tiene que usar el literal
  tal cual, no el texto escapado.
- **Dos títulos duplicados.** Hay dos eventos llamados "Día Tranquilo" con
  contenido distinto. Van con identificadores separados.
- **Dos eventos con descripción condicional** (rumores de cambio de división y
  retiro de un rival). No valía sustituir cuatro cadenas seguidas: ahora el
  código elige el bloque entero de la variante, así que la rama que salga está
  traducida completa.

### Notas de consecuencia

Son las 171 frases que el jugador lee DESPUÉS de elegir. Una tarjeta traducida
con la consecuencia en español es exactamente el fallo que el diseño por
bloques quería evitar, así que cuentan como parte del trabajo. Van 62; quedan
109.

`test/eventos_texto_test.dart` incorpora un test que cuenta las tarjetas
traducidas y exige las 128: si alguien añade un evento con el texto escrito a
pelo, la cuenta baja y el test cae.

**178 tests en verde** (3 pasadas). `flutter analyze`: 0 errores.

## Dos arreglos de bulto

### Te cortaban por un mal contrato aunque llegaras 14-1

Aviso del jugador: entra en la UFA por la Contender Series con 14-1, gana el
debut, pierde la siguiente, y no le renuevan.

Medido, el 1-1 sí renovaba siempre. El problema estaba un paso más allá: un
**1-2 en el contrato de debut acababa en corte el 79% de las veces** y un 0-2
el 100%, y —lo importante— **daba igual quién fueras**. La decisión miraba solo
el tramo que acababa de terminar, así que un prospecto por el que la promotora
acababa de apostar se jugaba el puesto exactamente igual que un veterano de
5-10.

Ahora hay un *margen de confianza* que se resta de la probabilidad de corte y
sale de lo que el peleador vale para la promotora: su récord de toda la
carrera, si está clasificado, su edad, su reputación, y si es su primer
contrato con ellos (cortar ahí es admitir que te equivocaste al ficharlo).

| con 1-2 en el contrato | antes | ahora |
|---|---|---|
| prospecto 14-1, 26 años | 79% | 26% |
| normalito 9-7, 30 años | 79% | 43% |
| veterano 12-14, 35 años | 79% | 47% |

Y el 0-2 pasa del 100% al 79%: a un prospecto todavía le puede caer una última
pelea para salvarse.

**Un trinquete escondido de propina.** La satisfacción de la promotora subía 15
por victoria y bajaba 20 por derrota, así que un peleador que ganara la mitad
de sus peleas veía cómo la promotora se hartaba de él sin remedio hasta llegar
a cero. Ahora la derrota resta 16: ganar sigue valiendo algo menos que perder,
pero ya no es una cuenta atrás. También bajó de 75 a 62 el escalón de corte de
la UFA con la promotora quemada, porque el margen de confianza ya descuenta
aparte.

### Demasiadas sumisiones

Entre dos peleadores de UFA con táctica neutra las sumisiones estaban en el
10%, por debajo del 20% real. Pero el jugador no pelea así: la IA saca el plan
de derribo muy a menudo, y ahí el reparto se rompía.

La causa: desde arriba en el suelo, la probabilidad de **buscar la sumisión era
del 42% (62% para un especialista) contra un 33% de castigar a golpes**. Se
buscaba la llave más que el castigo, y como el castigo desde arriba es la vía
normal de acabar una pelea en el suelo, contra un luchador salían **tres
sumisiones por cada KO**. En el MMA real es al revés.

Bajado a 23% (36% para un especialista):

| | antes | ahora |
|---|---|---|
| contra un luchador | KO 10% / SUB 14% | KO 11% / SUB 9% |
| manteniendo distancia contra un luchador | KO 5% / SUB 16% | KO 4% / SUB 10% |
| luchador contra luchador | KO 6% / SUB 18% | KO 8% / SUB 9% |

El KO vuelve a mandar salvo si te dedicas a mantener la distancia contra un
luchador, que es exactamente cuando no debería mandar.

`test/contract_renewal_test.dart` (5 tests). **183 tests en verde** (4 pasadas).
`flutter analyze`: 0 errores.

### El sorteo del árbitro pesaba más que los peleadores

El jugador avisó de que ahora no se llega nunca a las tarjetas. Midiendo con la
configuración de la partida —árbitro sorteado y la lógica de táctica de la IA
copiada de `main.dart`— aparece que el motor SÍ llega a decisión el 63% de las
veces. Pero también aparece de dónde sale la sensación:

| árbitro | KO | decisión |
|---|---|---|
| justiciero | 35% | 55% |
| permisivo | 11% | 76% |
| impaciente | 19% | 69% |

Un sorteo sobre el que el jugador no decide nada cambiaba el carácter de la
pelea **más que la pegada y la mandíbula de los dos peleadores juntos**. Con
una racha de árbitros justicieros no ves una tarjeta.

Recortado a la mitad (sesgo de parada 22 → 11 y −14 → −7; multiplicador de
derribo 1,25 → 1,12 y 0,85 → 0,93). Ahora justiciero 29% y permisivo 14%: el
estilo se nota, pero no manda.

**Reparto final, reproduciendo la partida entera** (árbitro sorteado + árbol de
decisión de la IA): **KO 25%, sumisión 12%, decisión 63%**. La referencia real
de UFC es 33/20/47, así que si acaso siguen faltando finalizaciones, no
sobrando. La regla de "si el jugador está tocado, la IA busca el KO" apenas
influye en el total (25% contra 24% sin ella).

**183 tests en verde** (3 pasadas). `flutter analyze`: 0 errores.

## La UFA era una puerta de un solo sentido

Dos avisos del jugador: nunca llega una oferta directa de la UFA —había que
entrar sí o sí por la Contender Series— y si te cortaban no te volvían a
llamar jamás, por bien que lo hicieras después.

Los dos salían del sistema de niveles de liga, y eran tres cierres encadenados:

1. **`_currentTier` se calculaba desde el contrato EN VIGOR.** Siendo agente
   libre valía 0. La UFA es nivel 5 y el salto máximo entre ligas era de 4, así
   que un agente libre no podía recibir una oferta de la UFA **nunca**. Ahora
   el nivel sale del historial: haber peleado en un sitio no se olvida.
2. **La regla "con 9+ victorias netas ya no te interesan ligas de tu mismo
   nivel, sube"** no contemplaba estar ya en lo más alto, donde no hay nada por
   encima a lo que subir. Excluía la UFA de forma permanente a cualquiera al
   que le fuera bien. Medido: 0 de 25 carreras recibían la llamada de vuelta
   tras un corte.
3. **Todas las vías alternativas de reputación topaban en prestigio 95** y la
   UFA tiene 100, así que la única puerta era reputación 120.

Arreglados los tres. Añadido también que un invicto del circuito regional con
stats de élite (14+ victorias netas y 78 de media) pueda saltárselo todo, que
es lo que pasa en el deporte real.

| escenario | antes | ahora |
|---|---|---|
| 16-1 con 84 de media, sin liga grande detrás | 0 de 25 | 25 de 25 |
| cortado de la UFA, reconstruido 18-4 | 0 de 25 | 25 de 25 |
| 10-8 con 68 de media (control) | — | menos de 4 de 20 |

`test/ufa_callup_test.dart` (4 tests), con el caso de control incluido para que
abrir la puerta no la convierta en un coladero.

## Realismo del reparto: dónde queda

Medido con todo puesto —árbitro sorteado, árbol de decisión de la IA copiado de
la pantalla de pelea y peleadores reales de UFA, 3.000 combates:

| | juego | UFC real |
|---|---|---|
| KO/TKO | 25% | 33% |
| Sumisión | 12% | 20% |
| Decisión | 63% | 47% |
| Decisiones divididas | 22% | ~25% |

Las finalizaciones reparten bien por asaltos —29% en el primero, 33% en el
segundo, 37% en el tercero—, así que no se concentran al principio ni al final.

Conclusión honesta: **faltan finalizaciones respecto a la realidad, no
sobran.** El reparto tiene variedad y las decisiones divididas están clavadas,
pero el juego es un 16% más conservador que la UFC de verdad.

**187 tests en verde** (3 pasadas). `flutter analyze`: 0 errores.

## Los nombres estaban cambiados; los apodos no

Repaso pedido por el jugador: comprobar que todos los peleadores tengan el
nombre cambiado pero sigan siendo reconocibles.

**Los nombres estaban bien.** Comprobado sobre los 2.401 peleadores contra una
lista de 217 nombres reales y 105 apellidos distintivos: **cero coincidencias
exactas y cero apellidos reales sin cambiar**. Tampoco hay un solo nombre
duplicado (2.401 de 2.401 únicos).

**Los apodos no se habían tocado.** Y el apodo identifica tanto o más que el
nombre: `Charles Oliveiro "Do Bronx"`, `Khamzat Chirgov "Borz"`,
`Alexander Vulkanoski "The Great"`, `Dricus Du Preez "Stillknocks"`,
`Justin Gaetzen "The Highlight"`, `Jiri Prochanek "Denisa"`. Nombre cambiado y
apodo real intacto: el conjunto es inconfundible.

La pasada anterior había cambiado algunos —"Shogunn", "Sugah", "Big Bones",
"Triple Corona"— así que fue parcial, no inexistente.

Revisados uno a uno los 128 clasificados de UFA, los no clasificados de UFA y
los clasificados de PFL, ONE, RIZIN, KOC y ACA. **100 apodos cambiados** con el
mismo criterio que los nombres: parecidos y reconocibles, pero no el real.

| ejemplo | antes | ahora |
|---|---|---|
| Charles Oliveiro | Do Bronx | Do Bronks |
| Alexander Vulkanoski | The Great | The Grand |
| Dricus Du Preez | Stillknocks | Stillstands |
| Justin Gaetzen | The Highlight | Highlight Reel |
| Aljamain Sterlington | Funk Master | Funk Machine |
| Paulo Corsa | Borrachinha | Borracha |
| Yair Rodarte | El Pantera | La Pantera |

Los apodos genéricos que quedan —"The Machine" (11 peleadores), "Borz" (lobo en
checheno), "The Great", "Money"— están en peleadores **sin relación** con el
dueño real de ese apodo, así que no identifican a nadie.

Dos casos aparte, del mismo problema:

- **`Hayato Sakuraba` y `Ryuta Sakuraba`**: el original es *Sakurai*, y se
  había cambiado por *Sakuraba*, que es el apellido de **otro peleador real**
  (Kazushi Sakuraba). Encima el apodo de uno era `R-Sakurai`, que delataba el
  original. Cambiados a *Sakurada*, que es la sustitución que ya se había usado
  para el propio Kazushi en la base.

Las ligas rusas y polacas (ACA, KOC) salieron limpias: sus apodos son el
apellido —ya cambiado— o invenciones.

**187 tests en verde** (2 pasadas). `flutter analyze`: 0 errores. 2.401
peleadores, 2.401 nombres únicos.

## Los diez fallos, el rediseño y la publicación (noviembre de 2026)

Sesión guiada por una lista de diez problemas vistos jugando. Cada arreglo lleva
test; lo que sigue es lo medido y la causa, para no repetirlo.

### Lesiones (`test/injury_rate_test.dart`)

De 9-12 lesiones al año a **1,1-1,2**, y de 32-43 días de baja media a **4-7**.
Crónicas de 1,7 al año a 0,1. Descansando, **cero**: `_avanzarDescansando` no tira
riesgo, y los eventos con riesgo físico se filtran con `_kEventosConRiesgoFisico`.

### Emparejamiento de la élite (`test/elite_matchmaking_test.dart`)

Causa: todo rival pasado se vetaba para siempre, y un veterano se quedaba sin
rivales de nivel. Ahora solo se vetan los tres últimos dentro del top 15, con red
de seguridad para no bajar a sin clasificar.

### Patrocinios (`test/sponsor_value_test.dart`)

Causa: las ofertas se ordenaban de peor a mejor y no había ninguna con los huecos
llenos. Ahora pagan por `valorDeMarca` y `multiplicadorComercial`, se ofrece
primero la mejor, una marca mejor puede sustituir a otra si paga 1,5 veces más, y
la renovación actualiza el precio.

### Mundo vivo (`lib/world_sim.dart`, `test/world_sim_test.dart`)

Tick anual en `_tickMundoAnual`: retiradas por edad y desgaste, promesas nuevas con
`potentialCap`, ascensos y descensos. Medido: Gaetzen fuera antes de 2033, top 6 de
la UFA renovado en 2040, 2 peleadores de 2026 en activo en 2047, y unos 3.130 en
total con un mínimo de 18 por división. El mundo se guarda en su propia clave.
Las promesas se miden contra el nivel con el que nació cada división: ver "Las ligas ya no
pierden nivel", al final.

### KOTS (`test/kots_rarity_test.dart`)

Era un 20 % por avance estando libre. Ahora 0,2 %, 0,15 % o 0,05 % según el caso,
con 360 avances de espera entre torneos.

### Victorias marcadas como derrota (`test/pro_fight_resolution_test.dart`)

Lo que se encontró: la simulación de títulos de NPCs podía dar derrotas y victorias
fantasma al jugador, el marcador en vivo contradecía al oficial en un 0,6 % de las
decisiones (ahora usa el juez mediano), la `D` de empate se confundía con derrota,
la racha de derrotas estaba invertida y había comparaciones por nombre. **El
historial siempre coincidió con el motor**: no se reprodujo literalmente "el diálogo
dice victoria y el historial derrota". `wonBy` e `isDraw` son la única fuente.

### Cinturón (`test/champion_integrity_test.dart`)

Causa común de "campeón en el ranking como contendiente" y "me quitaron el cinturón
sin pelear": el intercambio de puestos ocurría antes de comprobar el título, así que
el registro `leagueChampions` nunca se actualizaba, y después una pelea de título
entre NPCs quitaba el cinturón. Ahora el registro es la única fuente, `rank == 0` le
obedece, se guarda con la partida y `_ligaDelJugador` cubre la ventana de renovación.

### Pelea: atrás, toalla y app cerrada (`test/fight_screen_test.dart`)

- Atrás en Android cerraba la pelea sin devolver el motor. Perder y pulsarlo borraba
  la derrota. Con `PopScope`, el resultado se entrega siempre.
- Una pelea empezada solo se abandona tirando la toalla: derrota por TKO, sin
  secuelas de KO (`tirarToalla`, método `TKO (Toalla)`).
- Cerrar la app en plena pelea ya no permite repetirla: `SaveGame.marcarPelea` deja
  la marca al sonar la campana y al volver se disputa sin el jugador. Si ya había
  terminado se respeta su desenlace (`guardarDesenlace`): sin eso, matar la app en
  el telón repetía una victoria ya ganada.
- Una decisión guardaba `round` 4 en una pelea a 3 asaltos. `asaltoFinal` lo acota.
- Los rótulos de caída, corte y llave salen de los contadores del motor, no de la
  narración.

### Guardado (`test/save_robustness_test.dart`)

Versión en la partida (`v`), copia de seguridad del guardado anterior con la que
se carga si el principal está ilegible (una copia corrupta nunca pisa a una buena),
lecturas tolerantes (un campo que falte toma su valor por defecto) y guardado al
salir de la app. Los errores de carga van al registro de Ajustes.

**Bug encontrado al hacerlo:** con el móvil por medio, un autoguardado tras el pesaje
volvía permanentes sus efectos. `_jugadorToJson` guarda al peleador sin `modsDeCorte`.

**Bug encontrado al hacerlo:** "Borrar partida" hacía `popUntil(isFirst)`, pero la
primera ruta ya es la carrera, así que seguía abierta y el autoguardado la recreaba.

### Reparto de finales

Sobre 6.000 peleas entre rivales de la misma liga y peso, con la IA en ambos lados:

| | antes | ahora | UFC |
|---|---|---|---|
| KO/TKO | 30,4 % | **29,9 %** | ~33 % |
| Sumisión | 11,4 % | **17,7 %** | ~20 % |
| Decisión | 57,1 % | **51,6 %** | ~47 % |
| Empate | 1,0 % | **0,8 %** | ~1 % |

Solo cambia `probSub`: base de 19 a 33 y techo de 42 a 52.

### Creación de personaje: los números mentían

La pantalla anunciaba +7/+4 por dificultad y +8/+6/+3 por estilo, y aplicaba +6/+3 y
+6/+4/+2. Decía que el tope era 85 y era 80. Ahora el texto del estilo se genera con
`_styleBonuses` y el de dificultad enseña los valores reales.

### Rediseño

"Noche de Velada": ver la sección 3 de `CLAUDE.md`. Reaprovechado de Draft to Glory:
fuentes, sonidos, `PhoneHubScreen`, pieles por club (aquí por promotora), transiciones,
confeti, registro de errores, nombres de promesas, consentimiento UMP, firma y
documentos de publicación. Las capturas se hacen con un test que pinta widgets
reales con las fuentes reales.

### Probado en el emulador

APK de release instalado y jugado de verdad: consentimiento, creación, firma con
IMAF, eventos, pesaje, cartel, pelea en automático, telón y resultado, cierre forzado
en plena pelea, reinstalación conservando la partida, móvil, Ajustes y textos legales.
Sin ningún error en el log. Lo que encontró y ningún test había visto:

- **135 frases de eventos con el dinero mal escapado:** salía "\\$1.500 el ciclo".
- **Los textos legales no existían:** `privacyBody` y `termsBody` no estaban en el
  diccionario, y el diálogo enseñaba la clave. Google Play exige ese contenido.
- **Azul contra azul:** con una promotora azul, jugador y rival salían del mismo color
  en el cartel y en el marcador. Ahora `AppTheme.rival` va en rojo en esos casos.
- **El resultado amateur enseñaba 0-0-0**, porque el amateur no toca el récord
  profesional.

Sigue sin comprobar con oído humano: el emulador no permite juzgar los sonidos.

### Carreras enteras (`test/carrera_completa_test.dart`)

Cada test mira un fallo por separado. Para revisar que todo aguanta a la vez se
simulan carreras de 15 años con peleas reales del motor, decidiendo como un jugador.
Resultado sobre 162 años, 531 peleas, 28 cinturones y 53 defensas:

| Comprobación | Resultado |
|---|---|
| Historial distinto del motor | 0 |
| Cinturón perdido sin pelear, o título mal asignado | 0 |
| Dos campeones, o registro distinto del ranking | 0 |
| Lesiones descansando | 0 |
| Lesiones al año | 1,0 |
| KOTS | 1 en 162 años |
| Patrocinio al final de una carrera de élite | unos 177.000 $/mes |
| Edad máxima en el mundo | 45 |
| Finales en las peleas del jugador | KO 27 %, sumisión 26 %, decisión 47 % |

**Lo que encontró: el verdadero origen del punto 2.** En `_simulateNpcRankedFights`
un sin ranking que ganaba a un #2 se intercambiaba con él, y el #2 caía de golpe a
sin ranking. La rama pensada para ese caso estaba detrás del intercambio y nunca se
ejecutaba. Por eso rivales de primera llegaban a la fecha como "unranked": en una
muestra, de 14 rivales sin ranking siendo top 5, los 9 de la UFA estaban en el top 15
cuando se firmó la pelea.

Corregido junto con:
- El rival firmado ya no pelea con nadie durante tu campamento.
- Una pelea por el título firmada no se juega antes con otro.
- El reajuste anual respeta el puesto del rival firmado.
- Un excampeón no cae a sin ranking si pierde con alguien de fuera del top 15.

Tras el arreglo quedan 8 de 302, y 7 son en AFL, que no tiene ranking real.

**Lo que encontró al repetirlo:** corrida una sola vez pasaba; repetida, fallaba una
de cada tres veces. La base trae a alguien con rango 0 en AFL, una liga sin cinturón,
y el cartel anunciaba "Pelea por el título" donde no se reparte ninguno. Ahora
`ligaTieneTitulo` limpia ese rango y `esPeleaPorTitulo` es la única comprobación. Tras
el arreglo, doce pasadas seguidas sin fallos, unas 72 carreras.

### La forma de BeStar Football

Los octógonos cortaban las cuatro esquinas. `CorteBorder` es la forma real de Draft
to Glory: lados rectos y solo la esquina inferior derecha cortada, en botones,
tarjetas y diálogos. También vienen de allí `FilaLinea` (fila con línea lateral de
color), las etiquetas con línea, la opción elegida rellena, el cartel de bloques
sólidos con franjas (`FixtureSlab`) y el marcador con el tanteo sobre blanco. Los 12
botones antiguos que llevaban colores propios pasaron a `CtaButton` y `GhostButton`.

**278 tests en verde.** `flutter analyze`: 0 errores y 0 avisos.

## Jueces con criterio y tarjetas oficiales

Los tres jueces eran la misma fórmula con ruido encima: discrepaban por azar, nunca
por criterio. Tampoco existían las faltas, y las tarjetas de cada juez se veían
durante la pelea, cuando en la realidad están selladas hasta que se leen.

### Lo que cambia (`lib/judges.dart`)

- **Doce jueces inventados**, tres por pelea. Ninguno se llama como uno real: los
  tres de antes eran calcos de nombres reales. Cada uno pesa distinto el daño, el
  volumen, la lucha y la agresividad, se equivoca más o menos, recuerda más o menos
  el último minuto y es más o menos duro con el 10-8.
- **Las Reglas Unificadas van por prioridad, no sumadas.** El golpeo y la lucha
  efectivos separan casi todos los asaltos. La agresividad solo se mira si ahí no hay
  diferencia, y el control de la zona solo si tampoco la hay.
- **El 10-8 sigue la regla real**: daño, dominio y duración. Los tres obligan; dos
  hacen que el juez se lo plantee según su dureza. Sin daño no hay 10-8, como desde
  el cambio de la ABC de 2025.
- **Faltas**: dedo en el ojo, golpe bajo, rodillazo a un rival en el suelo, nuca,
  agarrarse a la jaula o al guante. Dependen de la disciplina y del cansancio, y el
  árbitro las castiga según su estilo.
- **Finales nuevos**: descalificación (`DQ`), sin resultado (`NC`, no cuenta en el
  récord) y decisión técnica. Una falta sin querer que deja a uno sin seguir va a las
  tarjetas si ya se han disputado dos asaltos de tres o tres de cinco, contando el
  asalto a medias; si no, sin resultado.
- **La prensa vota**: diez medios puntúan la pelea por su cuenta. Si ocho o más ven
  otro resultado es una decisión polémica: noticia, público y revancha pendiente.

### Medido, 8.000 peleas con rivales reales de cada liga

| | Antes | Ahora | UFC |
|---|---|---|---|
| Unánimes | 80,0 % | 77,2 % | 77,1 % |
| Divididas | 16,7 % | 19,0 % | 20,4 % |
| Mayoritarias | 1,6 % | 1,7 % | 2,5 % |
| Empates | 1,7 % | 2,1 % | 1,5 % |
| Asaltos con nota exacta distinta entre jueces | no medido | 25,9 % | 23,1 % |
| Asaltos 10-8 | 5,0 % | 5,0 % | 4-5 % |
| Peleas con punto quitado | 0 % | 1,5 % | 1,6 % |
| Descalificaciones | 0 % | 0,2 % | 0,26 % |
| Decisiones polémicas | no existían | 2,4 % | |

Las cifras reales salen de recuentos públicos de agentmma.com y FightMatrix, y del
texto de las Reglas Unificadas de la ABC. Son fuentes con periodos y denominadores
distintos: sirven de orden de magnitud, no de decimal exacto. Los empates quedan algo
por encima porque el 10-8 compensado por dos 10-9 deja 28-28.

### Cinco asaltos

`maxRounds` no se asignaba en ningún sitio: hasta los títulos eran a tres asaltos, así
que una tarjeta de campeonato nunca podía ser 50-45. Ahora `Manager.asaltosDe` da
cinco a las peleas por el título y a los combates estelares, los que enfrentan a dos
del top 5 de una liga con cinturón.

### La tarjeta

- **Durante la pelea** las tarjetas están selladas. La tira de jueces pasa a ser lo
  que dice tu esquina de cada asalto: tuyo, suyo o apretado. El marcador sigue siendo
  el del juez central, para que nunca contradiga el veredicto.
- **Al acabar** se leen como las lee el anunciador: las notas sin decir de quién son,
  y después el tipo de decisión y el ganador (`LecturaDecision`). Se salta con un
  toque y con reducir movimiento aparece entera.
- **La cartulina** (`TarjetaOficial`) trae cada asalto de cada juez, las deducciones y
  el voto de la prensa. Debajo, asalto a asalto, qué pasó y si los jueces se dividieron.
- El historial guarda la decisión con sus tarjetas.

## Lo que se trajo de Draft to Glory en esta tanda

| Qué | Dónde | De dónde |
|---|---|---|
| Rueda de prensa tras título, rivalidad, polémica o gran victoria, con el coste a la vista | `rueda_prensa.dart`, `widgets/rueda_prensa_screen.dart` | `press_conference_screen` |
| Gala de fin de año, premio a premio, solo si estás nominado | `premios.dart`, `widgets/gala_screen.dart`, `Manager._prepararGala` | `gala_ceremony_screen` |
| Cara a cara con cada rival y pedir la revancha | app Archivo, `Manager.carasACara`, `pedirRevancha` | `rivalry_screen` |
| Historia del cinturón, reinado a reinado | Ranking, `Manager.historiaDelCinturon` | `league_annals_screen` |
| Aviso que baja por arriba cuando la noticia va de ti | `widgets/aviso_movil.dart` | `phone_push_layer` |
| Gráfica de evolución, pelea a pelea | `widgets/grafica_evolucion.dart` | `progression_chart` |
| Bono de la noche: pelea o actuación | `FightEngine.bonoDeLaNoche` | el jugador del partido |

Todo cambio de campeón pasa ahora por `_nuevoCampeon`, y `FightRecord` guarda año,
mes, nivel, si era por el título y el bono. Las partidas antiguas cargan con esos
campos a cero: la gráfica solo pinta las peleas que tienen el dato.

**320 tests en verde.** `flutter analyze`: 0 errores y 0 avisos.

## Peso por peso: ligero (noviembre de 2026)

Primer peso del repaso contra la realidad. Se ha mirado cada liga por separado, con
datos en crudo y no con resúmenes de buscador. La base pasa de 2.401 a 2.500
peleadores, y de 362 a 477 ligeros.

### Cómo se ha hecho

1. **Roster real:** listas de Wikipedia en texto crudo, leídas celda a celda.
2. **Actividad real:** las páginas "2025 in …" y "2026 in …", carta por carta. Es la
   prueba de quién sigue en la liga, y destapó movimientos que ninguna lista recogía.
3. **Ranking:** la web oficial de cada promotora.
4. **Récord, edad y finales:** fichas de Wikipedia y Sherdog. En Sherdog hay homónimos:
   si el récord no cuadra con la lista de la liga, manda la lista.
5. **Antes de crear a nadie** se busca en toda la base, porque muchos ya estaban en otra
   liga o en otro peso. Esos se mueven: no se duplican.

Los nombres nuevos siguen la regla de siempre: mismo origen y ritmo, sin recortar
letras, y ninguno coincide con el nombre real.

### Resultado por liga

| Liga | Ligeros | Campeón | Ranking | Fuente del ranking |
|---|---|---|---|---|
| UFA | 41 → 99 | Gaethje | top 15 oficial | ufc.com, 20-10-2026 |
| PFC | 46 → 39 | U. Nurmagomedov | top 10 oficial | pflmma.com, 10-09-2026 |
| ACL | 24 → 45 | Shaikhaev | top 15 oficial | aca-mma.com |
| KSV | 32 → 28 | vacante, hace de campeón Mircea | top 10 oficial | kswmma.com |
| OKT | 19 → 43 | Legierski | top 10 oficial | oktagonmma.com, 23-10-2026 |
| ONI | 16 → 20 | Tang Kai | propio | la ONE ya no publica ranking de MMA |
| RIZ | 32 → 26 | Luiz Gustavo | propio | Rizin no tiene ranking |
| CWL | 8 → 25 | Ieuan Davies | propio | su web bloquea el acceso |
| RFC | 6 → 12 | Kamil Magomedov | propio | sin ranking |
| DPT | 4 → 9 | Juri Ohara | propio | sin ranking |
| SHO | 12 | Yuji Ephoevi-Ga | propio | sin ranking |
| AMK | 19 | Sarnavskiy | propio | sin ranking |
| DWC | 6 → 7 | no hay título | propio | Contender Series, temporada 10 |
| M2 | 10 → 7 | sin confirmar | propio | liga casi parada |
| CBC | 12 | vacante, hace de campeón el mejor | sin revisar | sin datos públicos |
| WOW | 28 → 27 | Umakhan Ibragimov | sin revisar | sin datos públicos |
| AKL, AFL | 17, 30 | | sin revisar | sin datos públicos |

"Propio" significa ordenado por títulos y resultados de 2025-26: es criterio nuestro,
no un ranking oficial.

### Errores que había

- **Duplicados:** Roberto Satoshi Souza y Roberto de Souza eran dos filas de Rizen para
  la misma persona. Jai Herbert estaba en CWL y en la Contender Series. Mansour
  Barnaoui, en la PFC y en M-2.
- **Fantasmas en la Contender Series:** cinco copias con "Jr" de peleadores de la UFA.
  Ahora son siete ligeros reales de la temporada 10 que no consiguieron contrato.
- **Japoneses en ACL:** restos del antiguo cruce de etiquetas ABYSS/ACA. Tres pasan a
  DEPTH y cuatro retirados salen de la base.
- **Pesos de la ONE:** su "featherweight" es a 155 libras, nuestro ligero, y su
  "lightweight" a 170, nuestro wélter. Había gente de 170 en el ligero.
- **Edades:** venían unos dos años por detrás.
- **Empates:** ningún peleador los tenía anotados. Se añaden en los ligeros tocados.

### Movimientos entre ligas

Parnasse pasa de KSV a UFA (#9). Abdullaev, de ONI a UFA. Legierski, de KSV a campeón
de Oktagen. Ohara, de Rizen a campeón de DEPTH. Aoki, de ONI a Rizen. Outlaw, Primus,
Manfio y Moraes, de PFC a ACL. Odintsov y Damkovsky, a ACL. Rzepecki, Staines, Herbert,
Green y Steele suben a la UFA. Wilde vuelve a CWL.

### Límites, para no engañarse

- **AKL, AFL, WOW y Combate:** ver la segunda pasada, que los corrige.
- **M-2:** su campeón real no está confirmado.
- **Quien se queda fuera de los rankings** sigue en la base solo si aparece en el roster
  o en una carta de 2025-26. El resto se ha quitado.
- **Gauge Young y Cássio Junior:** sus KO y sumisiones son una estimación.
- **Kamil Magomedov:** récord y edad de una sola fuente, porque Sherdog da un homónimo.
- **Atributos de las altas:** calculados con el nivel de la liga y su forma de ganar.
  No salen de ninguna fuente.
- **Partidas ya empezadas:** guardan su propio mundo. Esto solo se ve en carreras nuevas.

`test/peso_ligero_test.dart` fija campeones, el top 15 de la UFA y la coherencia de
rankings y récords.

**327 tests en verde.** `flutter analyze`: 0 errores y 0 avisos.


## Peso por peso: ligero, segunda pasada

Tres encargos: mirar WOW de verdad, llenar lo que faltaba en todas las ligas y medir a
todos con la misma vara. La base pasa de 2.500 a 3.000 peleadores, y de 477 a 1.003
ligeros, y entran ocho promotoras nuevas. Solo el ligero está en esta escala: ver los límites.

### WOW

Se han leído sus 57 carteles de Sherdog y su Instagram. Los carteles sirven para saber
quién pelea; el récord sale siempre de la ficha actual, porque un cartel de hace dos años
trae uno viejo.

- **Campeón confirmado:** Umakhan noqueó a Hooi por el título en WOW 31 (1.º asalto).
- **Récords inventados:** Dieye era 2-1 y es 5-0. Villena era 17-6 y es amateur, 13-6.
  Quien no ha debutado como profesional lleva su récord amateur: el juego no separa los dos.
- **Fuera:** cuatro filas sin rastro en ningún cartel. Duque pasa a Oktagen y Primera a
  wélter, que es donde pelean.
- **Mal pesados:** siete de WOW estaban en mosca, gallo, pluma o wélter y pelean a 155.
- **Climent Club:** Hamli entra en la PFC y Visanzay en Cage Warlords. Torres y Richardson,
  que acaban de llegar a WOW, pelean a 145: entrarán al peinar el pluma.

### Las demás ligas

AMK, DEPTH, Shoto, Road, Combate y AFL se han contrastado con todos sus carteles de
2025-26. Sale quien no ha peleado allí a 155 lb desde entonces, salvo quien sigue activo
según su ficha. M-2 no tiene eventos desde 2025 y conserva sus filas. AKL tampoco tiene
fuente: sigue igual, sin verificar.

### La lista de Fight Matrix

Fight Matrix ordena 1.482 ligeros, pero la web pública solo enseña los puestos impares. Los
pares se recuperan de la línea "Last Fight" de sus rivales: se ven **972**. De cada uno se
ha buscado la ficha de Sherdog, cotejando la fecha de su última pelea para no coger a un
homónimo (890 confirmados así, 28 por récord, 40 por nombre exacto).

La regla la puso el usuario: nadie entra en una liga que no ha pisado. Una primera versión
repartía a todos por región y se deshizo.

| Situación | Peleadores | Qué se hace |
|---|---:|---|
| Ya estaban en la base | 243 | Se quedan, con el récord al día (28 lo tenían viejo) |
| Última pelea en una promotora del juego | 76 | Entran en ella |
| Última pelea en una promotora nueva | 126 | Entran en ella |
| Pisaron una liga del juego desde 2022 | 75 | Entran en la última que pisaron |
| Nunca pisaron una liga del juego | 420 | Fuera |

La UFA y la Contender Series no cuentan como liga pisada: quien salió de ahí fue cortado o no
ganó contrato. Quince que estaban en otro peso se han movido en vez de duplicarlos.

### Promotoras nuevas

Entran las que siguen activas en 2026, aportan muchos ligeros a la lista o tienen nivel alto,
y cubren un hueco del mapa. Por ahora **solo tienen ligeros**: los demás pesos se llenarán al
repasar cada uno. Mientras tanto, un jugador de otro peso pelea allí contra rivales generados
(`_buildLeagueRoster`), y la simulación anual va metiendo gente en esos pesos con los ascensos.

| Real | En el juego | Región | Prestigio | Ligeros | Campeón |
|---|---|---|---:|---:|---|
| Jungle Fight | Selva Fight (SLV) | Brasil | 24 | 35 | Marcelo Medeiras |
| Jue Cheng King | Jue Sheng Kings (JSK) | China | 26 | 63 | Rustambek Nurzhanayev |
| Black Combat | Blackout Combat (BKC) | Corea del Sur | 30 | 36 | Sin datos: el mejor |
| Fury FC | Furia Fighting Championship (FUR) | EE.UU. | 38 | 47 | Hector Saenze |
| Hexagone MMA | Hexa MMA (HXM) | Francia | 42 | 35 | Sin datos: el mejor |
| Fight Nation Championship | Fight Nations Tour (FNT) | Balcanes | 45 | 29 | Marko Bojkovac |
| LFA | Legado Fight Alliance (LGA) | EE.UU. | 47 | 73 | Ansar Khamzaliev |
| UAE Warriors | Gulf Warriors (GWR) | Golfo Pérsico | 56 | 24 | Vladyslav Rudnilov |

Las plantillas salen de la lista de Fight Matrix y de sus carteles de 2025-26, donde hay otros
211 ligeros que la lista no enseña. El campeón es quien ganó su última pelea profesional
por el título. Los carteles amateur de Fury FC también se marcan como título: casi coronan a
Dayton Biggs, que no tiene peleas profesionales, y Saenz es el campeón de verdad. El último
título de Hexagone lo ganó Varela, que ya pelea en KSW.

Los nombres de las altas salen de reglas por terminación de apellido. Se revisó una muestra,
no la lista entera.

### Una sola vara de medir

El nivel sale de los puntos de Fight Matrix, que comparan a todos los ligeros del mundo:

```
Puntos  15  24  48  83 150 300 600 1200 2677
Nivel   66  70  74  77  81  85  88   91   94
```

Encima van cuatro correcciones. Desde los 36 años se resta 0,7 por año, con un tope de 6.
Hasta los 25 años con una derrota o ninguna se suma 1. Estar en la UFA suma 1,5 y en la
PFC 0,5, porque Fight Matrix infla a los invictos regionales. Hay suelo por liga en las
grandes (UFA 73) y techo en las de entrada (WOW 75, AFL 67).

La forma sale de cómo gana y cómo pierde cada uno: KO y decisiones mueven golpeo y pegada,
sumisiones la sumisión, KO sufridos el mentón, sumisiones sufridas la defensa de derribo.
Cuanto más bajo el nivel, menos picos: pegar en un circuito regional no es pegar en la élite.
Los 30 mejores del mundo van a mano. Sin puntos en la lista, manda la liga y el récord.

| Liga | Ligeros | Media | Mejor |
|---|---:|---:|---:|
| UFA | 103 | 79,9 | 94 |
| PFC | 74 | 75,3 | 89 |
| ONI | 23 | 73,9 | 83 |
| RIZ | 27 | 73,8 | 84 |
| ACL | 77 | 73,3 | 86 |
| M2 | 7 | 72,8 | 82 |
| DWC | 10 | 72,3 | 75 |
| KSV | 33 | 72,3 | 82 |
| GWR | 24 | 71,8 | 80 |
| OKT | 51 | 71,2 | 79 |
| AMK | 43 | 71,0 | 82 |
| LGA | 73 | 71,0 | 82 |
| FNT | 29 | 70,9 | 80 |
| CWL | 55 | 70,8 | 81 |
| RFC | 16 | 69,6 | 79 |
| CBC | 15 | 69,2 | 77 |
| FUR | 47 | 69,1 | 77 |
| SHO | 19 | 68,5 | 76 |
| JSK | 63 | 68,2 | 77 |
| HXM | 35 | 68,2 | 75 |
| BKC | 36 | 68,2 | 76 |
| SLV | 35 | 67,8 | 76 |
| DPT | 24 | 67,6 | 77 |
| WOW | 37 | 66,5 | 75 |
| AKL | 17 | 65,9 | 68 |
| AFL | 30 | 62,3 | 67 |

Klose baja de 85,1 a 75,5, con 62 en sumisión. Umakhan queda en 75,0 y Fiore en 74,9: 13 de
los 103 de la UFA están por debajo del mejor de WOW.

### Medido

- **Mundo:** unos 20 ms por año simulado con 26 ligas.
- **Veinte años:** WOW bajaba de 66,5 a 58,7 y AFL de 62,3 a 54,4, igual que con la base
  anterior. Corregido después: ver "Las ligas ya no pierden nivel".

### Límites, para no engañarse

- **Solo el ligero está en esta escala.** Los demás pesos siguen en la anterior, con la UFA
  en 86: hasta peinarlos, un ligero sale más flojo que un wélter de su misma categoría.
- **Ligeros sin plaza:** 420 de la lista no están en el juego porque su promotora no ha
  entrado. Las que más dejan fuera son Shooto Brazil y Ares (11 cada una), Octagon (10),
  OpenFC y Cage Fury (9).
- **Faltan 510 puestos pares** de la lista, que la web no enseña, y 4 de los 972 sin ningún
  dato: Lucas Rodrigues, Luis Gomez, Ilesidin Teshaev y Carlos Alexandre.
- **Los 75 que pisaron una liga del juego** pelean hoy en una promotora que no está. Su sitio
  es el más cercano a la realidad, no la realidad.
- **AKL y M-2:** sin verificar. En AKL los récords no salen de ninguna fuente.
- **Combate, AKL, Black Combat y Hexagone** no tienen título conocido: el mejor hace de campeón.
- **Tapology no se ha usado:** prohíbe por escrito el acceso automatizado.
- **Partidas ya empezadas:** guardan su propio mundo. Esto solo se ve en carreras nuevas.

`test/peso_ligero_test.dart` fija también los campeones de las ligas nuevas y que ninguna
quede con menos de 18 ligeros.

**333 tests en verde.** `flutter analyze`: 0 errores y 0 avisos.


## Las ligas ya no pierden nivel

El usuario lo vio en el resumen: en 20 años simulados WOW perdía 8 puntos de media y AFL
otros 8. No era del roster nuevo: con la base anterior pasaba igual. Y no solo las de entrada:
en 30 años la ACL bajaba 6 y Oktagen 7.

### Por qué

`nuevaPromesa` crea a cada promesa unos 5 puntos por debajo de la media de su liga, para
que tenga margen de crecer. Esa media era la del momento. Cada año los mejores suben de liga
y entran promesas por debajo: la media baja un poco, la siguiente hornada sale aún más baja,
y así cada año. Abajo del todo no llega nadie de una liga inferior que lo compense.

### Qué cambia (`lib/world_sim.dart`)

- **El nivel de referencia es el del nacimiento del mundo**, por división (`liga|peso`), no
  el de ahora. Lo calcula `nivelesDeDivision`, se guarda en `Manager.nivelesMundo` y viaja
  en la partida (`'niveles'`). Las partidas anteriores lo toman de su mundo al cargar.
- **Si una división está por debajo de su nivel, las promesas llegan más hechas:** el doble
  de lo que le falta, hasta 6 puntos.
- **Los ascensos saltan las divisiones que una liga aún no tiene.** Las ocho promotoras nuevas
  solo traen ligeros: la gente de los demás pesos subía a divisiones que nadie repone ni
  recorta, y el mundo pasaba de 3.000 a más de 4.000.

### Medido, 30 años y tres semillas

| Liga | Al empezar | Antes del arreglo | Ahora |
|---|---:|---:|---:|
| UFA | 83,3 | 80,7 a 80,9 | 83,5 a 83,9 |
| PFC | 80,2 | 75,1 a 75,2 | 79,8 a 80,0 |
| ACL | 76,5 | 70,5 a 70,9 | 75,4 a 75,7 |
| OKT | 71,3 | 63,0 a 64,3 | 70,7 a 71,0 |
| CBC | 67,2 | 59,1 a 60,6 | 66,2 a 66,7 |
| WOW | 65,4 | 54,9 a 55,8 | 64,2 a 64,3 |
| AFL | 61,6 | 50,6 a 51,3 | 60,3 a 60,6 |

Media de la liga entera, todos los pesos. En ligero la deriva queda también por debajo de
1,5 puntos. Los pesos de las ligas nuevas que aún no tienen roster siguen vacíos, el mundo
crece hasta unos 3.680 por el mínimo de 18 por división, y un año cuesta 12-16 ms.

`test/world_sim_test.dart`: ninguna liga se mueve más de 3 puntos en 20 años, y el nivel de
referencia sobrevive a guardar y cargar.

**334 tests en verde.** `flutter analyze`: 0 errores y 0 avisos.


## Fallos que encontró el jugador (noviembre de 2026)

Uno a uno, con una prueba que reproduce cada aviso y falla con el código anterior.

| Aviso | Causa | Arreglo |
|---|---|---|
| Gano al #1 de AFL y quedo #2; gano a un sin ranking y quedo #11 | La AFL se reordenaba por victorias y estadísticas cada vez que se miraba, con el jugador dentro | Ranking por resultados, como en las demás (`ranking_afl_test`) |
| AFL no tiene campeón | Estaba excluida del cinturón | Reparte título; el último real del ligero (AFL 33, 2023) está vacante y hace de campeón el #1 |
| Gano a Topuria y al mes me lo ofrecen como campeón | Las peleas simuladas por el título daban la oportunidad a quien acababa de perder contigo; el editor de nombres no renombraba historial ni campeones | Quien te acaba de ganar no opta; si eres el #1, el cinturón te espera; el editor renombra todo (`topuria_test`). Fuera 11 clones de la Contender ("Ilia Topurava Jr"...) |
| Dos defensas y el ranking dice 0 | La defensa solo se sumaba a la ficha | Se suma al registro; las partidas viejas la recuperan al cargar |
| La noticia dice #4 y el ranking #3 | Al perder no se cerraba el hueco | El ranking se rehace de una vez; quien te gana desde atrás se queda tu puesto |
| Pelea "sin resultado" sin motivo | El motor no guardaba la causa | Se cuenta la falta, el autor, el asalto y que no cuenta en el récord |
| Con mi academia no puedo entrenar | Entrenar exigía gimnasio de alquiler | Vale la academia, y si no se puede se dice por qué (`academia_test`) |
| Dejo la UFA y nadie más me ofrece nada; me cortan y solo me llama la UFA; pierdo la Contender y nadie me ficha | "No retroceder de liga" sin margen; la Contender contaba como liga de carrera; un corte no dejaba marca | Libre, te fichan hasta dos escalones por debajo; la Contender no cuenta; quien te corta vuelve tras 3 victorias seguidas (UFA) o 2 (`ofertas_libre_test`) |
| En 2030 WOW son casi todos nuevos; los creados desde cero aparecen en la UFC | Ascensos masivos y huecos tapados con inventados con récord en cualquier liga | Fichajes de las ligas de debajo (tope 5 por división y año, 2 salidas como mucho), promesas con 0-0 solo en las regionales, fichajes de fuera para las grandes salvo la UFA, descensos a una liga de su región (`relevo_test`) |
| No se puede ver el historial de los demás peleadores | Solo el jugador tenía historial: los demás sumaban victorias sin rival ni fecha | Cada pelea del mundo queda apuntada en los dos peleadores (las cinco últimas): la del año simulado contra alguien de su división, las de título y ranking, y la tuya en la ficha del rival. Se guarda con la partida, un número por pelea, y se ve tocando a cualquiera en el ranking o en la ficha del próximo rival (`historial_peleadores_test`) |
| El #6 de la AFL llega a 2027 sin una pelea (visto en la ficha del rival) | El cierre de año saltaba al top 10 de tu peso en todas las ligas porque "ya pelea durante el año", pero las peleas semanales solo existen desde prestigio 20: en AFL, WOW, AKL, CBC y Hombres de Honor ese top 10 no peleaba nunca | Solo se salta donde hay peleas semanales (`kPrestigioPeleasSemanales`). Sin el arreglo pelean 3 de 9 en un año; con él, todos |

**Revisado en todas las ligas.** `todas_las_ligas_test` repite cada caso en cada liga con
cinturón, en ligero y en wélter: un campeón por división, ganar al #1 te hace #1, la noticia
de la derrota dice el puesto real, las defensas se ven, nadie gana el cinturón por detrás,
quien te corta no vuelve sin racha y otras te fichan, ninguna promesa inventada llega a la
UFA y cada liga conserva a más de la mitad de quienes siguen en activo en cuatro años.

### El nivel volvía a caer, por los fichajes

La prueba de los 20 años falló al añadir el historial. No era el historial: medido con y sin
él, la ACL perdía entre 2,6 y 3,3 puntos en cinco tiradas, y la prueba pasaba por suerte.
Lo había traído el mercado nuevo. Los huecos de las grandes se cubrían fichando de abajo a
quien se quedara a seis puntos del nivel de **ahora**: si la división ya había bajado, el
listón bajaba con ella, el mismo trinquete que tenían las promesas.

- El listón es el nivel con el que nació la división, o el de ahora si ha subido.
- A seis puntos solo se ficha si la división no ha perdido nivel. Si lo ha perdido, el hueco
  lo cubre un fichaje de fuera, que ya llega con el nivel corregido.

Medido en 20 años y cinco tiradas, deriva de la media de cada liga:

| Liga | Antes | Ahora |
|---|---:|---:|
| UFA | +0,1 a +0,7 | +0,9 a +1,1 |
| PFC | −1,4 a −2,0 | −0,1 a +0,5 |
| ACL | −2,6 a −3,3 | −0,6 a −1,1 |
| OKT | −0,2 a 0 | −0,4 a 0 |
| CBC | +0,2 a +0,6 | +0,4 a +0,8 |
| WOW | −0,6 a −1,0 | −0,6 a −0,9 |
| AFL | −1,0 a −1,2 | −0,8 a −1,1 |

El precio, en seis años y tres semillas: unos 50 fichajes de fuera más (+4%) y 80 internos
menos (−6%). En la ACL los que no venían en la base pasan del 41% al 48%; en PFC, del 40% al
42%. Es mucho relevo en seis años, pero viene sobre todo de las retiradas.

**363 tests en verde.** `flutter analyze`: 0 errores y 0 avisos.


## Vuelta a los nombres reales

El jugador: "pon todos los nombres reales de los peleadores y ya los cambiaremos más
adelante". Los scripts y las correspondencias de la pasada anterior se perdieron con la
carpeta temporal, así que se reconstruyeron en `tool/nombres/`, que ahora vive en el
repositorio.

### Cómo

El cambio por derechos conservó casi siempre el nombre de pila y el principio del
apellido (Justin Gaethje es "Justin Gaetzen"), pero no las estadísticas: entre abril y el
cambio se reequilibró la base y después se peinó el ligero. Se empareja por nombre, y el
peso, la liga, la edad y el récord desempatan. Fuentes de nombres reales (11.437):

- **La copia de abril** de la base, anterior al cambio (`Escritorio/DJ Music/2026/fighter_database (1).dart`).
  En git no queda ninguna versión con los nombres reales.
- **Wikipedia**: plantillas actuales de UFC, PFL, ONE, Rizin, KSW, Oktagon, ACA, Brave,
  Road FC e Invicta, la lista general y la de campeones, con el peso de cada sección.
- **Fight Matrix**: las ocho divisiones masculinas, 7.875 nombres (`fight_matrix.py`;
  su robots.txt no restringe nada).

Confianza alta: mismo nombre de pila, el apellido empieza igual, se parece mucho y no
hay otro candidato cerca; si el nombre solo sale en Fight Matrix, pila idéntica y cuatro
letras del apellido. Las 1.100 dudosas se revisaron a mano (`revisadas.tsv`): las que se
reconocen (Conor McGregor era "Connall McGregan", Tom Aspinall "Tom Ashfield") se ponen;
las que no, se quedan como estaban. Un nombre real equivocado es peor que uno cambiado.

### Resultado

- **2.027 nombres reales puestos**, con su apodo real cuando la copia de abril lo tenía.
  `tool/nombres/aplicadas.tsv` guarda cada cambio para deshacerlo cuando toque.
- **956 se quedan como estaban**: casi todos de ligas pequeñas sin fuente, los de la AKO
  (la copia de abril ya traía allí nombres recortados como "Abas Baro") y los inventados.
- **6 duplicados fuera**: un clon "Senzo Ikedano Jr", una pareja de WOW con estadísticas
  idénticas y cuatro del peinado del ligero metidos dos veces con dos nombres cambiados
  distintos (Kolton Englund en Fury y en la PFL, entre otros). El ranking ligero de LGA se
  rehízo sin el hueco.
- **Partidas empezadas**: `lib/nombres_reales.dart` (generado) lleva de cada nombre
  cambiado al real y `Manager.ponerNombresReales` lo aplica al cargar, con historial,
  campeones y rivales. Los renombrados del editor apuntan al nombre real.
- **El editor no deja repetir nombre**: dos peleadores con el mismo nombre son uno para
  el juego. Así empezó el "Topuria y Topurava" del aviso.

Verificado en el emulador: una partida de 2028 guardada con los nombres de antes carga
con Gaethje campeón y Topuria, Tsarukyan y Usman Nurmagomedov detrás.

### Lo que sale al jugar: fechas del historial

Las peleas del cierre de año se fechaban con el año nuevo (el cierre corre ya en enero) y
se colocaban delante de las de ranking más recientes: en febrero de 2028 una ficha
enseñaba peleas de septiembre de 2028. Ahora llevan el año cerrado y cada pelea entra en
su sitio por fecha. Las partidas que ya las tenían mal fechadas las conservan hasta que
salen del historial.

**368 tests en verde.** `flutter analyze`: 0 errores y 0 avisos.


## Economía de un peleador de verdad

El jugador: "patrocinios de 5.000 al mes son mucho; el dinero tiene que estar apretado,
como en la vida real; nos conviene que vean anuncios, aunque no muy pesados". En su partida
tenía 284.000 dólares en la AFL al segundo año.

### Medido antes

Cuentas por concepto (nuevo: `Manager.apuntar`, que también enseña el banco del móvil) en
carreras que empiezan en la AFL con 10.000 y sin ver anuncios (`test/economia_test.dart`):

| Segundo año en la AFL | Patrocinios | Bolsas | Bonos | Saldo final |
|---|---:|---:|---:|---:|
| Antes | 33.000 a 106.000 | 3.200 | 5.000 | 46.000 a 101.000 |
| Ahora | 1.600 a 5.500 | 2.400 a 7.100 | 0 a 800 | −3.600 a 9.400 |

### Qué cambia

- **Las marcas pagan según dónde peleas** (`exposicion`): una regional cobra entre el 20% y
  el 50% de la tarifa; desde prestigio 40, entera. Las de primera fila no llaman a nadie de
  una liga pequeña (`_techoDeMarcas`). El multiplicador de estrella tiene techo (2,5).
- **Bolsa a ganar o perder**: perdiendo se cobra la mitad. La oferta lo dice.
- **Bolsas de la élite rebajadas**: un novato de la UFA cobraba 90.000 por pelea; ahora unos
  30.000. Las renovaciones tienen techo (3 veces la base en regionales, 5 en primera fila,
  10 en la élite): un veterano llegaba a siete millones al año.
- **Bonos, PPV y premios de la gala**, proporcionales: el bono de la noche fuera de las grandes
  es media bolsa (era 5.000 fijos); la parte del PPV solo la cobra el campeón de la UFA o quien
  pelea por su título; la gala paga una bolsa de la liga (eran 16.000 en la AFL).
- **Eventos de fama** (reality, Hollywood, videojuego, exhibición, vapeo, youtuber, libro…)
  solo para quien pelea en una liga con nombre; los de pelea pagan según tu bolsa.
- **Inversiones**: el texto decía "por semana", se cobraban una vez al mes y el capital no
  volvía (el fondo "seguro" hacía perder 840). Ahora pagan al mes una rentabilidad real (del
  5% al 36% al año según riesgo) y devuelven el capital; si se hunden, recuperas lo que queda.
- **Anuncios**: fuera el botón fijo de la barra (5.000-20.000 sin límite). El dinero por
  anuncio sale de vez en cuando con el saldo bajo, una vez al mes como mucho, y paga media
  bolsa de tu liga. El rescate por deuda deja la cuenta en positivo con lo justo (daba
  10.000-50.000: endeudarse salía a cuenta). Los demás anuncios siguen como estaban, en su
  momento: al firmar o renovar, la lesión, la fatiga, el descuento del gimnasio, la ficha del
  rival y el intersticial tras algunas peleas.
- **Partidas empezadas**: al cargar una de antes, los contratos de patrocinio se recalculan
  con la tarifa de hoy, solo hacia abajo (versión 3 del guardado).

Arriba se sigue ganando mucho: quien llega a campeón de la UFA pasa del millón.

### El fallo que quedaba en la noticia de la derrota

La prueba de "la noticia dice el puesto real" fallaba una de cada diez pasadas. Reproducido
con 3.000 derrotas: en 8 la noticia decía #8 y el ranking #7. La noticia se escribía al
rehacer la lista, pero la pelea termina con un avance del calendario en el que pelean otros
de la división. Ahora se escribe al acabar el día, con el puesto que enseña el ranking: 0 de
3.000.

**376 tests en verde.** `flutter analyze`: 0 errores y 0 avisos.


## Peso: cortes, categorías y una noche en otro peso

*(La parte del cuerpo, el corte y el pesaje está rehecha en «Peso de verdad», más abajo. La
noche en otro peso y el cambio de categoría siguen igual.)*

El jugador: "un sistema muy detallado para subir y bajar de peso, con riesgos, también para
una sola pelea, realista". Lo que había no medía nada: el límite se leía buscando "kg" en
"Lightweight (155 lbs)" y salía 120 para todas las categorías, el peso natural era 77 para
todo el mundo, la dieta de definición llevaba el peso hacia los 120 y el resultado del pesaje
no se enseñaba.

### Cómo es ahora (`lib/peso.dart`)

- **Límites reales** de cada categoría (56,7 a 120,2 kg) y un **peso natural** de calle, el
  típico un 10% por encima del límite. La dieta lo mueve 2 kg al mes (volumen, definición) o
  1,2 (keto), entre el típico de la categoría de abajo y el de la de arriba.
- **El corte se mide en % del peso**: hasta un 10% es lo normal, del 10 al 13% duro, del 13 al
  16% peligroso y por encima casi imposible. De eso salen la probabilidad de dar el peso
  (con la disciplina, la edad, el cansancio y el nutricionista), lo que cuesta en cardio y
  barbilla para esa pelea, y el **riesgo de acabar en el hospital** sin pelea ni bolsa en los
  cortes peligrosos. Fallar el peso: multa del 20% y la pelea sigue.
- **El tamaño cuenta**: pequeño para la categoría pegas y encajas peor, pero llegas con más
  gasolina; grande, pegas más y lo pagas en el corte.
- **El pesaje enseña las cifras** de cada opción (corte normal, agresivo, no cortar) y el
  resultado.
- **Cambiar de categoría** (Gimnasio, "Peso y categoría"), a la de al lado, con lo que pasa
  explicado antes de confirmar: tu cinturón queda vacante y lo hereda el #1, entras sin
  ranking o en el #10 si eras top 5, y se cae la oferta pendiente.
- **Una noche en otro peso**: a veces (8% de las ofertas, del #2 al #15) la promotora te ofrece
  pelear en la categoría de al lado contra alguien de un puesto parecido, con un 25% más de
  bolsa si subes y un 15% si bajas. Se pesa con ese límite, no es por ningún cinturón y no
  mueve el ranking de nadie; el récord sí.
- **Partidas empezadas**: el peso corporal de antes no medía nada y se reinicia al típico de
  su categoría (versión 4 del guardado).

`test/peso_test.dart`: límites, corte normal frente a imposible (hospital incluido), tamaño,
dieta, cambio de categoría con el cinturón, la noche en otro peso sin tocar rankings, que esas
ofertas lleguen pero no al #1, y el guardado. Verificado en el emulador: panel de peso, pesaje
con cifras y su resultado.

**385 tests en verde.** `flutter analyze`: 0 errores y 0 avisos.


## Minijuegos de entrenamiento

El jugador: "minijuegos para entrenar igual que en Draft to Glory". Allí cada ejercicio se
simula o se juega, y la precisión hace la sesión de ×0,7 a ×1,3. Aquí igual: junto a
"Avanzar 2 días" (fuera y dentro del campamento) está "Jugar la sesión", y la calidad
multiplica la probabilidad de mejorar de esa sesión; no la sustituye.

Los de Draft to Glory dependen de dibujos de fútbol, así que son nuevos, con la misma mecánica
y la estética del juego (`lib/widgets/minijuegos.dart`), uno por tipo de trabajo:

| Juego | Para | Cómo |
|---|---|---|
| Manoplas | jab, cruzado, ganchos | toca cuando la manopla pase por la diana |
| Saco | patadas | mantén para cargar y suelta en la franja dorada |
| Entrada | derribos, clinch, suelo, sumisiones | espera a que baje la guardia y entra rápido; adelantarse falla |
| Esquiva | movimiento, sprawl, defensa | apártate al lado contrario del golpe |

Recorrido: explicación (con Cancelar, que no entrena), juego y resultado con el porcentaje y
lo que vale la sesión. `test/minijuegos_test.dart`: el reparto, que una sesión perfecta mejora
más que una floja (medido: más de 1,3 veces), cada juego y el recorrido entero. Verificado en
el emulador.

**392 tests en verde.** `flutter analyze`: 0 errores y 0 avisos.


## Plantillas más grandes y veteranos que se retiran

El jugador: "que las ligas mantengan todos los años aún más plantilla, 40-70 es poco, y que
se vayan retirando los más viejos con el paso de los años".

- **Mínimo de 50 por división** (`kPlantillaMinima`, era 18), en todas las ligas salvo la UFA,
  que se queda con su plantilla real (a ella solo se llega fichado), y la Contender, que es una
  prueba de una noche. Una carrera nueva nace con el mundo ya relleno con peleadores con
  carrera hecha; una partida de antes se amplía al cargar. El mundo pasa de 2.983 a unos 6.700.
- **Se mantienen cada año**: las grandes reponen hasta 12 por división y año fichando fuera
  (eran 5, y con el mínimo nuevo Oktagen bajaba de 401 a 213 en 15 años); el tope de lo que
  pueden llevarse de una división pequeña se mide ya contra 60 (con 40, Selva Fight perdía
  la mitad de su gente en cuatro años).
- **Los veteranos se retiran antes**: la curva sube a partir de los 35, estar arriba protege
  menos (campeón ×0,6, top 5 ×0,75) y un veterano por debajo del nivel de su liga cuelga los
  guantes. Medido en 15 años: los de 38 o más pasan del 5% del mundo al 1,5-1,8%.
- **El ranking enseña la plantilla entera** (se cortaba en 40).

Medido en 15 años con el mundo relleno: todas las ligas conservan su plantilla, el nivel de
cada una se mueve menos de 2,5 puntos, un año simulado cuesta unos 100 ms y el mundo guardado
pesa unos 660 KB recién creado. Verificado en el emulador: la AFL ligero de una partida
guardada pasa de unos 30 a 50 al cargar.

`test/plantillas_test.dart`: el relleno (sin tocar la UFA, nombres únicos, con carrera hecha),
que se mantiene diez años con los veteranos fuera, y la partida de antes ampliada al cargar.

**395 tests en verde.** `flutter analyze`: 0 errores y 0 avisos.


## Peso de verdad: cuerpo, campamento, corte de agua y jaula

El jugador: "haz más realista lo de subidas y bajadas de peso, mucho". La versión anterior
movía un solo número dos kilos al mes según la dieta, y el pesaje lo comparaba con el límite:
no había campamento, ni agua, ni rehidratación, ni músculo, ni rival en la báscula.

### El cuerpo (`lib/peso.dart`, `Manager._pesoDelDia`)

- **Músculo y grasa por separado.** Un ligero típico: 67 kg de músculo y 77 de calle, con un
  13% de grasa. Cada carrera nueva recibe uno de su categoría, con algo de variación.
- **Cada dos días**: el músculo crece entrenando según la dieta (con volumen y pesas, unos
  0,4 kg al mes a los 27 años, menos pasados los 30) hasta un techo genético, y se pierde
  parado, lesionado o con los años (desde los 33). La grasa va hacia su punto, que ponen la
  dieta, la vida, la disciplina, la edad y las lesiones: deprisa hacia arriba después de una
  pelea (el rebote), despacio hacia abajo.
- **Las dietas dicen lo que hacen** (antes prometían efectos que no existían): normal, 13% de
  grasa; volumen, 16% y músculo; definición, 9%; keto, 10%.
- **Gráfica del peso** de los últimos 120 días en el Gimnasio, con el límite: se ve el
  campamento, el pesaje, la rehidratación y el rebote.

### El campamento

- Con una pelea firmada, la dieta del campamento baja grasa hacia el peso con el que se quiere
  llegar a la semana de pelea: un 9, 7 o 5% por encima del límite según el plan (suave,
  normal, duro), a un máximo de 0,5, 1 o 1,5% del peso por semana. La disciplina y el
  nutricionista deciden cuánto se cumple.
- Bajar deprisa, o con poca grasa ya, cuesta: más cansancio, sesiones que rinden menos y
  músculo perdido. Medido en 44 días desde 80 kg: el plan suave llega con 77,7 kg, el normal
  con 75,7 y el duro con 73,9, perdiendo 1,2 kg de músculo y con el doble de cansancio.
- **La previsión se enseña antes**: en el campamento (Inicio), en el Gimnasio y en cada oferta
  de pelea. Con poco aviso no da tiempo a la dieta y el agua se dispara.

### La semana de pelea y el pesaje

- Se mide el **agua que queda por sacar**, en % del peso: hasta un 7% es lo normal, pasado el
  9,5% duro, pasado el 12% peligroso; por encima, casi imposible. De ahí la probabilidad de dar
  el peso (con la disciplina, la edad, el cansancio, el nutricionista y los cortes extremos
  recientes) y el riesgo de hospital.
- **Tres métodos**: carga de agua (lo que se hace hoy), sauna y baños (da el peso más a menudo,
  pero se rehidrata peor y hay más riesgo) y no cortar (multa del 30%).
- **Medio kilo de margen** en las peleas sin título, como la libra de la UFC; en las de título,
  el límite exacto.
- **Te pasas por un kilo o menos**: una hora más de sauna (con más desgaste) o aceptar la multa,
  del 20% hasta un kilo y del 30% por encima. El rival puede negarse a pelear (15% más un 12%
  por kilo, hasta el 55%): sin pelea ni bolsa.
- **El rival también se pesa** y falla un 3% de las veces (un 7% los que cortan mucho): pelear
  igualmente, con el 25% de su bolsa para ti, o no pelear y cobrar lo de presentarte, sin que
  cuente para el contrato.
- **Rehidratación**: unas 30 horas, sin gotero. Cuanto más se saca, peor se recupera; el agua
  que falta se paga esa noche en cardio y barbilla.
- **En la jaula cuenta lo que pesa cada uno.** Cada peleador del mundo sube con su peso (entre
  un 5,5 y un 13% sobre el límite; sale de su nombre, siempre el mismo). Más grande: más
  potencia y barbilla, algo menos de cardio; más pequeño, al revés. Se ve en la presentación
  de la pelea y en la ficha de cada peleador.
- El pesaje se guarda con la partida: cerrar la app no repite un pesaje fallado.

### Consecuencias

- **Pelea por el título**: quien no da el peso no puede ganar el cinturón. Si el aspirante
  falla y gana, el campeón lo conserva; si el campeón falla y gana, queda vacante y se lo
  juegan los dos siguientes del ranking. Si quien falló pierde, todo va como siempre.
- **Dos pesos fallados** (o un fallo y un hospital) en poco tiempo: la promotora te sube de
  categoría. Se olvida uno al año.
- **Cortes extremos** (más de un 9,5%): cada uno complica el siguiente, y desde el tercero
  reciente cuestan un punto de barbilla para siempre. Se olvida uno al año.
- **Peso pactado**: si vas pesado a dos semanas, a veces la promotora ofrece pelear 2,3 kg por
  encima a cambio de un 10% de la bolsa. No es por ningún cinturón.

### Cambiar de categoría y los eventos

- El cambio es inmediato; el cuerpo tarda meses. El Gimnasio y el diálogo de confirmación dicen
  con cuánto llegarías a la semana de pelea, el agua que sacarías, con cuánto subirías a la
  jaula frente a los de allí y si para bajar tendrías que comerte el músculo.
- Los eventos de peso dicen la verdad: "corte de peso infernal" solo sale si vas 2,5 kg por
  encima del plan a dos semanas, y su opción rápida baja dos kilos de verdad; el mareo en la
  sauna, solo la semana de pelea con un corte de verdad; "te pagan por bajar" sale entre
  peleas y te baja de división; el viejo catchweight (tu rival fallaba el peso semanas antes
  del pesaje) es ahora el peso pactado.

`test/peso_test.dart`: el cuerpo típico, el rebote y el músculo con volumen (con techo), el
campamento con sus tres planes y su previsión, el poco aviso, el corte normal frente al
imposible, el margen sin título, sauna frente a carga de agua, la rehidratación y el tamaño,
la segunda oportunidad en la báscula, el rival que falla, los cuatro casos del cinturón, la
subida obligada, los cortes extremos, bajar con mucho músculo, el peso pactado, los eventos y
el guardado (también de partidas de antes). `test/weight_cut_test.dart`: los efectos del corte
son solo para ese combate. `test/carrera_completa_test.dart` mira ya el campeón de la categoría
en la que estás: un evento puede bajarte de división a mitad de carrera.

Verificado en el emulador con una partida guardada de antes (versión 4): el cuerpo sale de lo
que pesaba (77,3 kg, 13% de grasa, 67,3 de músculo); en el campamento el peso baja día a día
hasta 75,2 kg, lo previsto al empezar; el pesaje por el título enseña los tres métodos con sus
cifras, la báscula marca 70,2 y el resultado cuenta el agua, la rehidratación (74,8 frente a
79,1 kg del rival) y lo que cuesta; la presentación de la pelea enseña el peso de cada uno; la
gráfica del Gimnasio dibuja la bajada, el pesaje y la vuelta; y la oferta siguiente avisa de con
cuánto se llegaría.

`flutter analyze`: 0 errores y 0 avisos.

## Eventos entre semana, rehechos de cero

El jugador: "tu rival ha fallado el peso, ¿quieres pelear en catchweight?", "te pone que tu
rival se ha lesionado y te lo van a cambiar y realmente no se cambia", "elimínalos todos porque
hay muchos que están muy mal y no tienen lógica. Y añade nuevos. Que no sean muy complejos y
que no revienten el juego".

### Lo que fallaba

De los 128 eventos, muchos prometían algo que el juego no hacía: "Cancelan tu pelea" y "Cartel
cancelado" dejaban la pelea firmada; "Pedir un sustituto" no cambiaba a nadie; "Peleas en el
extranjero" pagaba una bolsa sin pelea; "Título interino" decía "estás dentro" y no había
pelea; "Rival superior" anunciaba un cambio de categoría que no pasaba. Otros salían fuera de
contexto: dietas y cortes sin pelea a la vista, el "catchweight" porque tu rival no daba el peso
semanas antes del pesaje. Y casi todos movían solo moral y fatiga, con cifras de hasta +15 de
carisma.

### El catálogo nuevo (`lib/random_events.dart`, textos en `lib/eventos_texto.dart`)

33 eventos (34 tarjetas: el sparring tiene dos versiones), en español, inglés y portugués. Las
reglas:

- **Lo que dice, pasa.** El texto del resultado lo escribe `_Efecto` mientras aplica cada
  cambio.
- **Solo sale cuando encaja.** Cada evento mira la partida y devuelve null si no tiene sentido.
- **Pequeños.** Un punto de un atributo, algo de fatiga o moral, dinero a escala de tu bolsa.
- **Nada que ya resuelva otra parte del juego.** Que el rival falle el peso se decide en el
  pesaje; la rueda de prensa y los patrocinios tienen su tarjeta.

| Cuándo | Evento | Lo que hace |
|---|---|---|
| Pelea firmada, 10+ días | Tu rival se lesiona | Un sustituto real de tu liga, elegido como cualquier rival, en la misma fecha; o se aplaza 24-32 días con el mismo rival. Nunca contra el campeón, en otro peso, en el K.O.T.S. ni de amateur |
| Pelea firmada | Vídeo del rival | +1 visión y −8 fatiga, o +1 cardio y +8 fatiga |
| Pelea firmada | Un sparring como tu rival | Pagando: +2 defensa de derribo si es luchador, +2 visión si es pegador |
| 10-40 días antes | Vas pesado | Solo si llegarías 1,5 kg por encima del plan y nunca por el título: peso pactado (+2,3 kg, el 10% de la bolsa para el rival) o dieta de choque (−2 kg, medio de músculo) |
| Pelea firmada | Tobillo torcido | Parar (−15 fatiga, −3 moral) o entrenar vendado: un 30% de 6-10 días de baja, y si no llegas la pelea se cae |
| Hasta 24 días antes | Día de prensa | Seguidores, +1 carisma y +4 de la promotora, o −4 de la promotora |
| Pelea firmada | Tu rival te provoca | Seguidores y +1 carisma, o +1 disciplina |
| Sin pelea, contrato y 24+ días desde la última | Pelea de última hora | Firma de verdad una pelea a 14-22 días con un 20% más de bolsa; la tarjeta dice con cuánto llegarías y el agua que sacarías |
| Recién peleado | Vacaciones | −30 fatiga, +10 moral y +1 kg que el cuerpo devuelve solo |
| Sin pelea | Daguestán, Tailandia, Brasil | Dos semanas fuera: dos atributos +1 y +15 fatiga |
| Sin pelea | Clases particulares, crítica en una entrevista | Dinero o descanso; seguidores o disciplina |
| Tras dos derrotas | Dos derrotas seguidas | +1 visión o +5 moral |
| Cualquier momento | Seminarios, novato, veterano (hasta 25 años), sparring que se calienta, fisio (cargado), rodillas (32+ años) | Atributos +1, fatiga; los dos de riesgo pueden dar una baja |
| Cualquier momento | Fotos, Hacienda (con 8.000+), coche averiado | Dinero proporcional a tu bolsa o tu cuenta |
| Liga con prestigio 40+ | Programa de televisión, anuncio nacional | Dinero y seguidores |
| Campeón actual | Homenaje en tu barrio | Seguidores, moral, reputación |
| Cualquier momento | Podcast, boda (+0,6 kg), familia, colegio, hospital | Moral, seguidores, carisma |

### Lo que cambia alrededor

- `Manager`: `sustitutoDelRival`, `cambiarRival`, `aplazarPelea`, `ofertaDeUltimaHora`,
  `firmarUltimaHora`, `bajaPorEvento` (cancela la pelea si la baja no te deja llegar, como una
  lesión entrenando) y `cambiarPeso`. La dieta de choque quita ahora medio kilo de músculo,
  lo que dice su texto.
- Una oferta de pelea ya no llega en el mismo avance que un evento: eran dos decisiones a la vez.
- Los eventos de pago solo salen si tienes el doble de lo que cuestan; si al elegir ya no te
  llega, no se cobra nada y se dice.
- No se repite ninguno de los diez últimos (`eventosRecientes`).
- Dos momentos: "un amigo se casa y tú estás en corte de peso" salía sin pelea ni dieta (ahora
  solo con pelea en menos de 24 días), y el sparring duro ya no sube la barbilla.
- Se van con el catálogo viejo "Te pagan por bajar de división" y "Mareo en la sauna".
- El resultado dice lo que cambia de verdad: con la moral a 98, "+2 moral" y no "+6"; lo que
  ya está en el tope no se menciona.

Encontrado jugando en el emulador y arreglado:

- Los dos seminarios salieron seguidos. Ahora los eventos de una familia (los dos seminarios,
  los tres viajes) cuentan como uno para no repetirse.
- Una charla en un colegio el mismo día de la pelea. En los dos últimos avances antes de la
  pelea ya no sale ningún evento: esos días son del pesaje.
- La carta de Hacienda "del año pasado" salió dos veces en 2029. Ahora es una vez al año
  (`anoDeHacienda`, se guarda).

`test/random_events_test.dart`, reescrito: todo evento sale en alguna situación, trae su texto
sin huecos y cambia algo; con el sustituto la pelea es contra quien nombra la tarjeta y en la
misma fecha; esperar mueve la pelea los días que dice; al campeón no se le sustituye; una baja
que no te deja llegar cancela la pelea; la pelea de última hora queda firmada con su rival, su
fecha y su bolsa, y solo llega a quien puede pelear; los de pelea no salen sin pelea; los de
pago, sin dinero; los de fama, en la AFL; no se repiten seguidos; un evento y una oferta no
llegan juntos; dos de la misma familia no salen seguidos; ninguno en los días del pesaje;
Hacienda, una vez al año. `test/peso_test.dart`: "Vas pesado" solo si vas pesado, y hace lo que
dice.

Verificado en el emulador con la partida del campeón de la AFL: salieron 17 eventos, cada uno
en su momento (los de la pelea con pelea firmada, Daguestán y Brasil entre peleas, el homenaje
siendo campeón), con su texto entero y cobrando lo que anuncian (el seminario $600; Hacienda,
7.150 × 1,2 = 8.580 al perder el recurso). Para ver los dos que más importaban se hizo una
compilación temporal que los ponía primero en la cola:

- **Tu rival se lesiona**: Iwanderson da Silva Caldas se cae y entra Samuel Tabia (8-5-0, #4).
  Tras aceptar, el cartel de Inicio pone "VS Samuel Tabia" con la misma fecha.
- **Pelea de última hora**: contra un #2 por $7.200 (2.400 × 2,5 de campeón × 1,2). Tras
  aceptar, el cartel dice "Faltan 22 días", lo que decía la tarjeta.

También se vio que la previsión de peso de una oferta por el título ya cuenta sin margen: 6,6%
de agua donde antes decía 6,0%.

Dos tests fallaban de vez en cuando por azar, y se han hecho firmes: "perder cobra la mitad de
la bolsa" (`economia_test`) contaba el momento de la licencia federativa (−60) del día que pasa
tras la pelea, una de cada ocho veces; y "el corte de agua cuesta cardio y barbilla"
(`weight_cut_test`) leía el pesaje cuando el rival se había negado a pelear.

`flutter analyze`: 0 errores y 0 avisos.


## Peso por peso: ligero, tercera pasada (noviembre de 2026)

El jugador: "vuelve a revisar todo el peso ligero para corregir fallos, añadir más
peleadores reales y poner todos en su última promotora, los que sean amateurs en la vida
real ponlos en el juego con 0-0 en profesional, además incluye muchos españoles". Y
sobre dónde meterlos: "todos los de AFL a AFL, HDH elimínalo [...] otros españoles que
roten de promotora o su promotora no salga los mandas a AFL, además AFL debe ser una gran
cantera en el juego para que los peleadores pasen a WOW, igual que otras promotoras pasa
lo mismo. Quiero el máximo de españoles reales".

La base pasa de 2.983 a 3.322 peleadores, y de 999 a 1.332 ligeros. Los españoles
reales del ligero pasan de 9 identificables (otros estaban con el nombre cambiado) a 221:
205 en la AFL (190 amateurs), 10 en WOW, 3 en Cage Warlords, Topuria en la UFA, uno en la
PFC y otro en LGA.

### Fuentes

Las herramientas están en el repositorio, en `tool/ligero/`, para no volver a perderlas:

- **Fight Matrix** (`fm_lista.py`, `fm_fichas.py`). La clasificación del 1-11-2026 enseña ya
  todos los puestos, no solo los impares: 1.478 ligeros, con la bandera de cada uno. Su
  ficha da nacimiento, récord, debut, gimnasio y fecha y promotora de la última pelea.
- **Sherdog** (`sherdog.py`). Carteles de cada promotora desde 2023, con el peso de cada
  pelea, y la ficha de cada peleador: nacionalidad, nacimiento, peso, gimnasio, y el
  historial profesional y el amateur por separado. La tabla "PRO EXHIBITION" no cuenta
  como profesional: Jordi Nacher pasaba por profesional de WOW con una exhibición.
- **El circuito español**: la AFL, WOW y The Battle Championship, y las 37 promotoras con
  eventos en España desde 2024 que salen en los historiales de los españoles (Hombres de
  Honor, Madness, WTE, Barcelona Fight League, LBS, Emporio, Fight 2 One...): unas 2.700
  peleas.
- `cruzar.py` lo junta con la base y escribe un plan; `aplicar.py` lo aplica, con las
  decisiones a mano de `manual.tsv`; `nombres_partidas.py` pone al día el mapa de nombres
  de las partidas guardadas.

### Dos cosas que no eran como se creía

- **La AFL es real**: la Ansgar Fighting League es la promotora nacional española, con
  eventos profesionales y una serie amateur por toda España.
- **Hombres de Honor también lo es** (27 eventos hasta 2025). El jugador pidió quitarla
  del juego: ya no está, y sus peleadores van a la AFL. Una partida guardada en Hombres de
  Honor carga en la AFL.

### Reglas

- Cada uno en su **última promotora**, si está en el juego.
- **Los de WOW, a WOW**: un español que pelea ahora en una promotora pequeña pero ha pisado
  WOW desde 2025 sigue en WOW (Zebenzui Ruiz peleó allí por el título en mayo).
- **Un español que rota entre promotoras que no están, a la AFL**, aunque tenga una pelea
  suelta en una grande (Kevin Perdomo: The Battle Championship, una en la ONE, otra vez
  The Battle).
- **Los amateurs, a 0-0 y todos en la AFL**, la cantera, si han peleado desde 2025. Antes
  llevaban su récord amateur como si fuera profesional. Su nivel sale de su récord
  amateur: entre 52 y 60, por debajo de los profesionales de la AFL.
- Un extranjero cuya promotora no está entra en la última liga del juego que pisó; si no
  pisó ninguna, se queda fuera.

### Lo que cambia

| | Peleadores |
|---|---:|
| Altas de Fight Matrix, en su última promotora (4 españoles) | 119 |
| Altas del circuito español, profesionales (13 españoles) | 30 |
| Altas del circuito español, amateurs a 0-0 (179 españoles) | 191 |
| Récord, edad o KO/sumisiones al día (de 564 cotejados; el resto ya lo estaba) | 89 |
| Nombre cambiado que pasa al real | 89 |
| Cambian de liga | 9 |
| Vuelven al ligero desde otro peso (Asakura, Barboza, Rutkowski, Tarchila, Magalhaes, Froes) | 6 |
| Salen del ligero a su peso real | 12 |
| Duplicado borrado (Felipe Freitas era Felipe Froes) | 1 |

- **La AFL pasa de 30 a 246 ligeros**, 212 de ellos amateurs. Media 55,2.
- **El cinturón profesional del ligero de la AFL está vacante.** Los títulos de Samuel
  Tabi (febrero de 2026) y Valentin Nifanti son amateur, y David Mora, el último campeón
  profesional (AFL 33, 2023), pelea ya en el wélter. Hace de campeón el mejor profesional,
  como en KSV.
- **WOW**: Umakhan Ibragimov campeón (le ganó a Hooi en junio de 2026); defiende contra
  Fiore el 12-12-2026.
- **Nombres cambiados que quedaban en la AFL y WOW**: Samuel Tabia era Samuel Tabi, Avel
  Santoro era Avel Santos, Isaac de Jesurun era Isaac de Jesus, Mor Dieng era Mor Dieye,
  Corneliu Rotarel era Corneliu Lascar Rotaru... Varios estaban además en el peso que no
  era: Adria Perez Carne, Patrick Lehane o Timur Kurbankadiev pelean en el wélter, y Maykel
  Becerra o Noe Paz en el pluma. En otras ligas: Rafa Garcia, Daniel Konrad, Gokhan Aksu...
  Se renombra solo si el récord y la liga cuadran: Renato Moicano se parecía a "Renato
  Canuto", y son dos personas.
- **Homónimos**: un récord que baja es de otra persona, y no se toca. Rasul Magomedov
  (semipesado, 14-0) y el ligero de la ACA (17-5) son dos.
- **Contender Series**: de los cuatro de la UFA cuya última pelea fue allí, se quedan
  los que ganaron (Abdullaev, Guaylupo, Sanches); George Staines perdió y pasa a la
  Contender.
- **Juri Ohara** sigue de campeón de DEPTH aunque su última pelea fuera en Road FC.
- **Top 15 de la UFA** del 3-11-2026: Nolan sube al 13 y Hooker baja al 14.
- **Partidas guardadas**: `lib/nombres_reales.dart` lleva los nombres de antes a los
  reales, encadenados ("Freddy Villenas" → "Freddy Villegas" → "Freddy Anthony Villena").
  También están en `tool/nombres/aplicadas.tsv`, para deshacerlos antes de publicar. Un
  nombre que ya es un nombre cambiado de antes no entra: Jordi Ribas, amateur de la AFL, se
  queda fuera porque el antiguo Jordi Ribas es Jordi Riba.

### La AFL, cantera de WOW (`lib/world_sim.dart`)

Cada año las ligas fichan a los mejores de las de debajo. Antes WOW fichaba de la AFL, pero
también la liga africana y la latinoamericana se llevaban a los españoles, y de WOW no
subía nadie: las internacionales estaban demasiado lejos en la escalera. Ahora:

- Una **liga regional** (prestigio menor de 48) **solo ficha en su región**.
- Una **internacional ficha al campeón y al top 5 de cualquier regional**, aunque esté
  lejos. El listón de nivel es el mismo.
- A igualdad, el fichaje **prefiere su continente**: un español de WOW tira a Cage
  Warlords, Oktagen o KSV antes que al Golfo.
- Una división grande ficha **más al año**: uno por cada doce de su plantilla, con un
  mínimo de cinco. El ligero de la PFC (89) se quedaba hasta siete por debajo de su
  objetivo según la semilla, también con la escalera de antes; ahora, entre dos y cinco.
  Con uno por cada diez se vaciaban las de abajo. `test/plantillas_test.dart` admite ya un
  10% de bajada (nunca menos de tres): tres eran el 3% de la PFC, y con seis semillas lo
  peor en diez años es un 9%, que se repone.

Medido en ocho años, dos semillas:

| | De la AFL van a… | De WOW van a… |
|---|---|---|
| Antes | WOW 37, liga africana 23, Combate 20, Selva 10, Shoto 10 | Shoto 27, Combate 23, Road FC 9 |
| Ahora | WOW 64-82, y de ahí Oktagen 11-14 y Cage Warlords | Cage Warlords 20-28, Oktagen 7-12, AMK, M-2, KSV, ACL, Rizen |

### Límites, para no engañarse

- **Solo el ligero.** Los demás pesos de la AFL y WOW siguen como estaban.
- **729 de Fight Matrix fuera**: extranjeros cuya última promotora no está en el juego.
  Para saber si pisaron una liga del juego hace falta su historial entero de Sherdog, y no
  se ha leído.
- **357 ligeros de la base sin ninguna fuente esta vez**: salieron de las plantillas y los
  carteles de las pasadas anteriores (Jue Sheng, LGA, Blackout, Hexa...). Se quedan. En la
  UFA hay algunos que llevan tiempo sin pelear en el ligero (Moicano, Kevin Lee, Azaitar):
  Fight Matrix ya no los clasifica.
- **Los atributos de las altas** salen de la vara de medir de la segunda pasada (puntos de
  Fight Matrix, o el récord si no los hay), no de ninguna fuente.
- **Edad**: a quien Sherdog no da fecha de nacimiento (casi todos los amateurs) se le pone
  una edad repartida y fija para cada nombre: de 19 a 26 si es amateur, de 24 a 32 si no.
  Con 23 para todos, en el emulador 180 de los 246 de la AFL tenían la misma edad.
- **Partidas ya empezadas**: guardan su propio mundo. Las altas solo se ven en carreras
  nuevas; los renombres, también en las guardadas.

`test/peso_ligero_test.dart`: la AFL como cantera, los amateurs a 0-0, cada español en
su sitio, el campeón de la AFL, los nombres reales y Hombres de Honor fuera.
`test/world_sim_test.dart`: de la AFL a WOW y de WOW a las internacionales, y casi ningún
español de la AFL en las regionales de otras regiones (como mucho tres en ocho años, tras
subir y volver a bajar; antes eran unos 50).

**437 tests en verde.** `flutter analyze`: 0 errores y 0 avisos.

### Canteras de la UFA (`lib/world_sim.dart`, `kCanterasUfa`)

El jugador, viendo la AFL subir a WOW: "últimamente de WOW también pasan a UFC, se está
igualando con Cage Warriors". La UFA fichaba solo por nivel, y el campeón de WOW (75)
perdía siempre frente a los de 80 de la PFC o la ONE. Ahora el campeón y el top 3 de
**WOW, Cage Warlords y LGA** (las canteras reales de la UFC: Cage Warriors y la LFA)
tienen preferencia al fichar la UFA, y se les mide con tres puntos de proyección, como a
quien todavía crece. `test/world_sim_test.dart`: un campeón de WOW de 26 años y nivel 79
sube directo a la UFA.

## Peso por peso: pluma, primera pasada (noviembre de 2026)

El jugador: "comienza con el peso pluma igual que todo lo que hemos hecho en el ligero,
incluye el máximo de peleadores en general y de españoles, reales, además corrige cosas
que no estén bien, mientras más metas mejor pero reales".

Mismas herramientas (`tool/ligero/`, con `pluma` de segundo argumento) y mismas reglas
que el ligero. La base pasa de 3.322 a 4.114 peleadores y **el pluma de 364 a 1.184**.
Los españoles reales del pluma pasan de 5 identificables a **190**: 179 en la AFL (161
amateurs), 9 en WOW y 2 en la PFL (Ignacio Campos y Kevin Cordero, en la PFL Africa).

### Fuentes

- **Fight Matrix**, división 6 (1-11-2026): 1.529 plumas, con su ficha.
- **Sherdog**: las fichas de los 419 plumas del circuito español (304 españoles, 341
  amateurs) y los carteles de títulos de cada promotora desde 2024 (`titulos.py`).
- **Historial de Fight Matrix** (`fm_historial.py`, nuevo): de los 869 extranjeros cuya
  última promotora no está en el juego, todas sus peleas. Fight Matrix tarda unos 20
  segundos por ficha; se leen seis a la vez.
- **ufc.com**: el top 15 oficial del 3-11-2026.

### Reglas nuevas (sirven también para el siguiente peso)

- **Quien pelea fuera del juego va a la última liga del juego que pisó desde 2023.** Así
  entran 200 más: 33 a LGA, 27 a Cage Warlords, 21 a la ACA, 17 a los UAE Warriors... La
  UFC y la Contender no cuentan: quien pelea fuera después de estar allí ya no sigue. Y un
  "AFL" a secas no es la Ansgar: hay una Arequipa Fight League en Perú, una Azteca en
  México y otras en Kirguistán y Egipto (Hassan Mandour va a los UAE Warriors, donde
  también peleó).
- **El Road to UFC no es la UFC**, aunque Fight Matrix lo llame así: solo el ganador del
  torneo firma. Quien viene de allí va a la Contender (Bin Xie, Yuito Yanagawa, Gwan Woo
  Lim...); quien ya estaba en una liga y cayó en el torneo vuelve a ella (Jin Aoi, DEEP).
- **Quien gana en la Contender Series firma con la UFA**: Erick Visconde (campeón de la
  LFA), Apollo Gomes, Tyshawn Williams, Tom Pagliarulo, Ian Escuza y Ramiro Jimenez.
- **Un campeón de la base que ya no lo es se va con su promotora**: Losene Keita perdió el
  de Oktagon y pelea en la UFC; Gleb Khabibullin, campeón de AMK en la base, pelea en la
  ACA. El que sí lo es se queda aunque haya hecho una pelea suelta fuera (Arata Mizuno,
  campeón de DEEP con una victoria en Rizin).
- **Las ligas sin nadie con puntos en este peso** (M-2, Combate, AKO, Road FC, la
  Contender, los profesionales de la AFL) se ponen a su nivel del ligero, ya medido: el
  M-2 del pluma estaba en 75, por encima de la ACA.

### Lo que cambia

| | Peleadores |
|---|---:|
| Altas profesionales, en su última promotora (200 por su historial) | 690 |
| Altas amateurs a 0-0, todas en la AFL | 176 |
| Récord, edad o KO/sumisiones al día | 131 |
| Sin Fight Matrix ni carteles, al día con su ficha de Sherdog (Yair Rodriguez, 20-5 y no 16-5) | 50 |
| Nombre cambiado que pasa al real (12 por parecido, 18 a mano) | 30 |
| Cambian de liga | 18 |
| Pasan al pluma desde otro peso (Kexel y Augusto, campeones; Racic estaba en el pesado) | 36 |
| Salen del pluma a su peso real (Sherdog: gallo, ligero o wélter) | 8 |
| Borrados: inventados, retirados de RISING sin rastro y duplicados del ligero | 74 |

- **Campeones**: Volkanovski (UFA), Khizriev (PFC), Alyshov (ONE), Shaidullaev (Rizin; en la
  base, "Razhabali Shaydullaev"), Omarov (ACA), Kaczmarczyk (KSW), Machaev (Oktagon), Bagley
  (Cage Warriors), Iida (Shooto), Mizuno (DEEP), Duisheev (Road FC), Ze Machado (WOW),
  Kexel (FNC), Augusto (Jungle Fight), Bang (Black Combat), Kobakhidze (Hexagone), Jizheng
  Wang (JCK) y Chipfumbu (UAE Warriors), según su última pelea profesional por el título.
  Cinco de la base no lo eran (KSW, Oktagon, Shooto, Road FC, WOW). Sin campeón profesional
  reciente, o porque se fue, hace de campeón el mejor: AFL (sus títulos de 2025-26 son
  amateur), Fury (Carlos Calderon debutó en la UFC en noviembre), LGA (Visconde firmó) y
  AMK.
- **La UFA del pluma, en la escala del ligero**: 80,0 de media, como el ligero (79,9).
  Antes, 85. El top 15 es el oficial (Patricio Freire es "Patricio Pitbull" en ufc.com).
- **Inventados fuera**: en la liga africana había "peleadores" con nombre de futbolista
  sudafricano (Katlego Mphela, Thulani Serero, Kagiso Dikgacoi...) y un "Jabulani Mokoena"
  (el balón del Mundial de 2010); en AMK, apellidos fabricados con -bek; japoneses
  inventados en la ACA; nombres retocados sin nadie real detrás ("Jeongjun Parkk", "Kim
  Jong-mann", "Marcus De La Cruzado"). Y del circuito español, los que no aparecen en
  ningún cartel desde 2023.
- **Homónimos**: un récord que baja sigue siendo de otra persona, salvo comprobado a mano:
  Nik Bagley (10-1, la base le daba 12-2) y Teruto Ishihara (14-15, no 17-10). En un
  renombre por parecido no se aplica: el récord de un nombre cambiado puede ser inventado
  (Taira Uehira, 10-3, es Taira Uehara, 8-4).

### Arreglos en toda la base

- **Apodos con el apellido inventado**: al volver a los nombres reales, a 207 peleadores
  de todos los pesos se les quedó de apodo el apellido cambiado (Theodore Bashford,
  "Bashfield"; Josh Hokit, "Hokum"). Ahora llevan su apellido real, como el resto de los
  que no tienen apodo conocido. `tool/nombres/apodos.py` lo hace y lo apunta en
  `aplicadas.tsv`, para que vuelva el de antes si se cambian los nombres al publicar.
- **Rankings con huecos**: quien pasa de un peso a otro dejaba su puesto libre en el de
  antes, y un ranking de menos de quince el juego lo completa con inventados. Lo cazó
  `test/rivalries_test.dart`: Oriol Arenas, Jose Sanchez e Iwanderson da Silva Caldas
  pelean en el pluma, el ligero de la AFL se quedó con doce y al jugador le tocaban
  rivales inventados, que no cuentan como revancha. `aplicar.py` cierra ahora los huecos
  de todos los pesos y completa con los mejores profesionales sin puesto (297 puestos).
- **Partidas guardadas**: los renombres del pluma van a `lib/nombres_reales.dart` (34), y
  salen del mapa los nombres que llevaban a un inventado que ya no está (12).

### Límites, para no engañarse

- **668 de Fight Matrix siguen fuera**: extranjeros que desde 2023 no han pisado ninguna
  liga del juego.
- **Unos 160 plumas de la base sin ninguna fuente** se quedan. `rastro.py` los busca uno
  a uno en Sherdog: a 50 los pone al día (con el mismo cuidado con los homónimos, y sin
  aceptar saltos de más de seis victorias o cuatro derrotas), pero la búsqueda no sirve
  para separar inventados de reales que llevan tiempo sin pelear: tampoco encuentra a
  Gracjan Szadzik, Dean Truelove o AJ McKee. Solo se han borrado los inventados sin duda;
  quedan dudosos en KSW, AMK, Combate o la liga africana, y retirados reales (Lance
  Palmer, Chris Wade, Kevin Belingon) que siguen en su liga.
- **Kevin Cordero, Ignacio Campos y otros españoles de la PFL** pelean en la PFL Africa o
  la PFL Europe, que en el juego son la PFC.
- **Ilias Bulaid**, ganador en la Contender en octubre, sigue en la Contender: Sherdog no
  respondió al leer su ficha.

`test/peso_pluma_test.dart`: campeones, top 15 de la UFA, rankings, la escala del ligero,
nombres reales, los que cambian de promotora, el Road to UFC, los rescatados por su
historial, los inventados, los apodos y el circuito español.

**455 tests.** Pasan todos menos, en cada batería completa, uno de los que dependen del
azar sin semilla (la fatiga del campamento en `peso_test`, el dinero de la AFL en
`economia_test`, las ofertas de una leyenda libre en `ofertas_libre_test`): cada vez uno
distinto, y sueltos pasan siempre (once de once el de peso, tres de tres los otros).
`flutter analyze`: 0 errores y 0 avisos.

## Ligero: rescate por historial (noviembre de 2026)

El jugador, sobre los 729 ligeros de Fight Matrix que se quedaban fuera: "mete esto como
el ligero" (como en el pluma). Con el mismo criterio que el pluma, sobre el ligero ya
aplicado (`aplicar.py ligero --solo-altas`: solo entra quien no está, y se corrige el
Road to UFC; lo demás de la tercera pasada no se toca).

- **138 ligeros más**, extranjeros cuya última promotora no está en el juego, en la
  última liga del juego que pisaron desde 2023: 38 a LGA, 18 a Fury, 12 a JCK, 11 a la
  ONE, 10 a Jungle Fight, 10 a FNC, 9 a la ACA... Kegan Gennrich (LFA en julio, ahora en
  la APFC de Anthony Pettis) va a LGA; Niko Aikonen, a la ONE. Siguen fuera 584 que desde
  2023 no han pisado ninguna liga del juego.
- **Road to UFC**: Maheshate Hayisaer, Darrius Flowers y Victor Martinez estaban en la UFA
  porque Fight Matrix llama "UFC" al torneo; pasan a la Contender.
- **La misma persona dos veces, con el nombre en otro orden** (`duplicados.py`): "Kai
  Tang" era el campeón Tang Kai; "Kyung Pyo Kim", Kim Kyung-pyo (se queda el del ranking,
  con el récord al día, 15-6); "Oh Ho Taek", del pluma de la ONE, es Ho Taek Oh, del
  ligero de Black Combat; "Hayisaer Maheshat", del pluma, es Maheshate Hayisaer. Las
  partidas guardadas van al que se queda. Felipe Douglas y Douglas Felipe, o Jin Tae Ho y
  Tae Ho Jin, son dos personas: récords y pesos distintos.
- **El peldaño de cada liga se mide en su ranking** (campeón y top 15) en
  `test/peso_ligero_test.dart`. La media de toda la plantilla bajaba con los de fondo: los
  nueve rescatados de la ACA, que ya pelean por debajo, la dejaban 0,2 por debajo de KSW
  con el mismo ranking. En el ranking la escalera es clara: UFA 85,4, ACA 78,4, KSW 75,6,
  Oktagon 74,2, WOW 68,8, AFL 63,7.

La base pasa de 4.114 a 4.248 peleadores. **457 tests en verde** (en esta batería no
falló ninguno de los de azar). `flutter analyze`: 0 errores y 0 avisos.
