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

## Los españoles en todos los pesos (noviembre de 2026)

El jugador: "céntrate en los españoles, igual que antes, el máximo". El ligero y el pluma ya
estaban peinados; en el mosca, el gallo, el wélter, el medio, el semipesado y el pesado entran
ahora los del circuito español y los españoles de Fight Matrix, con las mismas reglas: los de
la AFL a la AFL, los de WOW a WOW, el español que rota o cuya promotora no está, a la AFL, y
los amateurs reales con 0-0 en la AFL. El resto de esos pesos se queda como estaba hasta que
se repase entero.

**Los españoles pasan de 436 a 1.058** (871 amateurs). La base pasa de 4.248 a 4.795.

| Peso | Antes | Ahora | Amateurs |
|---|---:|---:|---:|
| Mosca | 2 | 80 | 68 |
| Gallo | 7 | 176 | 136 |
| Pluma | 192 | 232 | 199 |
| Ligero | 222 | 246 | 214 |
| Wélter | 9 | 202 | 164 |
| Medio | 2 | 62 | 47 |
| Semipesado | 2 | 40 | 30 |
| Pesado | 0 | 20 | 13 |

Contados por la bandera de su ficha (Sherdog) o de Fight Matrix. Entran también los
extranjeros que pelean en el circuito, con la regla de siempre (la última liga española del
juego que pisaron desde 2022).

### Fuentes

- **El circuito español en Sherdog**: los carteles de 2023-26 de las 40 promotoras ya leídas
  (2.744 peleas) y las fichas de todos sus peleadores, no solo los del ligero y el pluma:
  1.144 más. Y una vuelta más (`bola_de_nieve.py`): los eventos en España desde 2024 que salen
  en los historiales de los españoles y no se habían leído, 21 (Furious FC, WAR MMA, Total MMA,
  Apex FC, King Fight League, La Batalla del Estrecho, Imperium, Golden Fight...), con 177
  fichas más. En total, 2.612 fichas.
- **Fight Matrix**: las clasificaciones de los seis pesos (1-11-2026) y la ficha de sus 35
  españoles (Joel Álvarez, Hecher Sosa, Fabià Sintes, Enoc Solves, Tato Primera...).
- A quien Sherdog no da peso (53, casi todos amateurs) se le pone el de sus combates en los
  carteles (`juntar_fichas.py`).

### Reglas nuevas

- **El juego es de hombres** (`mujeres.py`). Sherdog no dice el sexo, pero las mujeres solo
  pelean contra mujeres: cada grupo de peleadores unidos por sus combates se etiqueta por sus
  nombres (una cuarta parte de nombres femeninos basta; así Fabià o Andrea no cuentan). Salen
  143 mujeres del circuito. En la base había 18 (`quitar_mujeres.py`): 11 amateurs de la AFL
  que entraron en las pasadas del ligero y el pluma, antes de que hubiera filtro, y 7 que
  colaban grupos con nombres que la lista no conocía (Aitana Álvarez, Dee Begley...).
- **Los de la AFL y WOW sin rastro** (`manual_espanoles.py`): un nombre cambiado de alguien del
  circuito pasa al real, revisado a mano uno a uno ("Joan Arasteo" es Joan Arastey; "Juanma
  Suaréz", Juan Manuel Suárez; "Daniel Laderas", Daniel Ladero Gartner). El parecido
  automático no basta: emparejaba "Daniel Oriolo" con Daniel Murillo. Si el real ya estaba en
  la base, es un duplicado ("Apollo Gomez" era Apollo Gomes; "Juanja Falcones", Juan Javier
  Falcón). Quien no sale en ningún cartel del circuito desde 2023 ni en Fight Matrix se borra,
  como los inventados del ligero y el pluma.
- **El nivel**: las altas llegan con la vara de medir de Fight Matrix. Lo que ya había en la
  AFL y WOW de esos pesos se pone a su nivel del ligero (`anclar`), y los españoles con puntos
  en Fight Matrix, a su nivel uno a uno (`renivelar` solo con puntos): Fabià Sintes tenía 67 en
  la UFA, por debajo del suelo de 73, y Manuel del Valle conservaba el 82,6 de KSW.
- **Un campeón que cambia de peso deja el cinturón**: sube el número uno (Miguel Navarro,
  campeón del ligero de la AFL, pelea en el wélter).

### Lo que cambia

| | Mosca | Gallo | Wélter | Medio | Semipesado | Pesado |
|---|---:|---:|---:|---:|---:|---:|
| Altas amateurs | 69 | 142 | 177 | 47 | 32 | 11 |
| Altas profesionales | 27 | 48 | 47 | 18 | 10 | 8 |
| Nombre cambiado que pasa al real | 15 | 16 | 12 | 13 | 1 | 2 |
| Duplicado borrado | 4 | 4 | 8 | 5 | 5 | 0 |
| Sin rastro, borrado | 31 | 25 | 32 | 27 | 20 | 2 |

Y en el ligero y el pluma, 35 y 57 altas más del circuito (`aplicar.py --solo-altas`).

- **Campeones**: Fabià Sintes (mosca de WOW) y Hecher Sosa (gallo de WOW) pelean ya en la UFC.
  En el mosca de WOW hace de campeón el mejor, Amir Malekpour, que peleó con Sintes por el
  título; en el gallo sigue Muhammad Mokaev, que ganó en WOW en junio. Joan Arastey, campeón del
  medio de la AFL (abril de 2025); Enoc Solves Torres, del semipesado de WOW.
- **Amateurs con récord inventado**: Oliver Buendía y Richard Proano llevaban 5-1 y 7-5 en WOW
  y son amateurs: a la AFL con 0-0, como los del ligero.
- **Partidas guardadas**: 86 renombres en `lib/nombres_reales.dart`; salen 34 entradas que
  llevaban a inventados ya borrados.

### Límites, para no engañarse

- **Solo los españoles y el circuito**: en esos seis pesos, el resto de ligas sigue como
  estaba. Fight Matrix se ha usado solo para los españoles.
- **Las mujeres se separan por nombres**: un grupo pequeño de mujeres con nombres raros
  podría colarse. El test busca algunas.
- **Los borrados son de la AFL y WOW**: en otras ligas puede quedar algún español inventado.
  Y alguno real se va por no tener rastro desde 2023 (Siyar Bahadurzada estaba en WOW, y no
  pelea desde 2022).
- **La partida guardada** pesa más con el mundo más grande: el test que la vigila pasa de 1.200
  a 1.500 KB (ocupa unos 1.215).

`test/espanoles_test.dart`: la AFL como cantera en todos los pesos, los 0-0 solo en la AFL,
cada español en su sitio, el nivel por puntos, nombres reales e inventados fuera, sin
mujeres, y un campeón y un ranking sin huecos en cada liga y peso.

**465 tests en verde.** `flutter analyze`: 0 errores y 0 avisos.

## Nueve arreglos de juego (noviembre de 2026)

El jugador, de una tacada: los NPC pelean demasiado, los patrocinios pagan demasiado, la
Contender deja rechazar, las ligas se renuevan muy deprisa, subir y bajar de peso es
demasiado fácil y sin consecuencias, tras la UFC te emparejan con desconocidos, en la UFC
hay récords negativos, y el ligero y el pluma tienen que llevar a todos los de Fight Matrix.

### 1. Los NPC pelean lo que pelean en la realidad

"Que peleen una vez al año las estrellas y dos o tres los normales como mucho". Medido en
tres años antes del arreglo: Topuria (#1 del ligero de la UFA) peleaba 4,3 veces al año,
porque era el aspirante de todas las peleas por el título simuladas, y los campeones del
peso del jugador llegaban a 5 (sus defensas y, encima, las peleas del cierre de año).

- **Estrella** (`esEstrella`): campeón o top 5 de la UFA, o campeón de la PFC, la ONI o Rizen.
  Una pelea al año y diez meses entre peleas; los demás, tres al año y tres meses.
- Las peleas de ranking y por el título de los NPC solo cuentan con quien puede pelear
  (`puedePelear`); el aspirante es el mejor del top 5 que esté listo, no siempre el #1.
- El cierre de año completa hasta el objetivo de cada uno (una si es estrella, de una a
  tres si no), contando las que ya hizo.

Ahora, medido igual: Topuria 1,3 al año, las estrellas menos de 1,8 de media (quien pierde
el cinturón deja de serlo y vuelve a pelear más), los demás 2 de media y casi nadie pasa de
tres. `test/peleas_npc_test.dart`.

### 2. Patrocinios a escala real

"Con un 5-1, 2.000 al mes es demasiado; investiga cómo son en la vida real". En la UFC no
se pueden llevar logos propios: Venum paga por pelea según la veteranía (4.000 dólares de 1
a 3 peleas, 4.500 de 4 a 5, 6.000 de 6 a 10, 11.000 de 11 a 15, 16.000 de 16 a 20, 21.000
desde 21; el campeón, 42.000; el aspirante, 32.000). En el circuito regional el patrocinio
es casi todo material y algo de dinero: un acuerdo modesto ronda las 300 libras por
campamento, no por mes.

`multiplicadorComercial` baja en todas las ligas: un 8% de la tarifa de la marca en la
AFL, un 12-16% en las de primera fila, de un 25% a un 140% en la UFA según el puesto, y
como mucho el doble con millones de seguidores (era 2,5). Un 5-1 de la LFA cobraba 2.000
al mes de una marca; ahora, unos 250. Un campeón famoso de la UFA, unos 40.000 de la mejor.
Las partidas guardadas bajan sus contratos al cargar (guardado versión 6).
`test/sponsor_value_test.dart`.

### 3. La Contender: el rival viene en el contrato

"Que no te deje rechazar, que en la oferta de contrato ya te pongan el rival y aceptes o
no". La oferta de la Contender trae el rival (con su ficha) y firmarla es firmar la pelea.
En la Contender una pelea ofrecida no se rechaza. `test/contender_test.dart`.

### 4. Las ligas se renuevan más despacio

"Han pasado seis años y las ligas ya están casi totalmente reemplazadas, sobre todo WOW".
Medido antes, en seis años: se retiraba el 44% de la base; en WOW seguía el 40-43% de su
gente y solo un 30-33% de su plantilla era de la base.

- Se retira mucho menos quien tiene de 30 a 35 años (en el circuito español se pelea pasados
  los 35); los veteranos, como antes, que el jugador pidió que se fueran retirando. Pesa
  menos no tener ranking o estar por debajo de la media de la liga.
- Baja de liga la mitad de quien ya no da el nivel (15%, era 30%).
- Una regional cubre sus huecos con su cantera aunque se quede a nueve puntos, como la UFA:
  WOW, con los profesionales de la AFL, que son gente real, en vez de con promesas
  inventadas. Una división de cantera muy grande (cien o más) cede tres al año.

Ahora: se retira en torno al 36% de la base, en WOW sigue el 45-50% y un 39-40% de su
plantilla es de la base. `test/relevo_test.dart`.

### 5. Subir y bajar de categoría, como en la realidad

Lo que dicen los datos: en una auditoría de 107 peleadores de la UFC que cambiaron de
categoría para siempre, los que subieron ganaron el 52,4% de sus peleas y los que bajaron el
52,2%: ni subir ni bajar sale gratis. Subir quita un corte que castiga y da recuperación;
bajar exige deshidratarse más, y un estudio de la Universidad del Fraser Valley con 60
peleadores midió menos fuerza en el tren superior, peor función cognitiva y peor capacidad
cardiovascular. El juego ya tenía el cuerpo (músculo y grasa), el corte de agua, la
rehidratación y el tamaño en la jaula. Lo nuevo:

- **No se cambia cuando se quiere**: una vez al año, salvo para volver a una categoría donde
  conservas puesto o si la promotora te sube por fallar el peso. Desde los 35 no se baja,
  salvo con un corte normal (ya pesas cerca del límite).
- **Los primeros cortes en la categoría nueva cuestan más**: diez puntos de probabilidad de
  dar el peso el primero, cinco el segundo, y uno más por cada año pasados los 30.
- **La deshidratación resta potencia** (hasta 6), además de cardio y barbilla.
- **Tras un corte duro se tarda en volver**: seis semanas más pasado el 9,5% de agua, tres
  pasado el 7%.
- **Se entra según lo que eras**: campeón con dos defensas o más que sube va a por el campeón
  de arriba, por el doble cinturón, y conserva el suyo; campeón sin defensas, al #3; top 5,
  al #8; top 15, al #13. Con ranking, los rivales son de ranking.
- **Numerado en más de un ranking**: el puesto de antes (o el cinturón, si vas a por el
  doble) se conserva un año; si no vuelves a pelear allí, se pierde y el cinturón queda
  vacante, como con los dobles campeones de la UFC. Lo enseña el ranking ("También: Campeón
  del peso pluma") y lo respeta el cierre de año. Con otra liga, se pierde.
- La ventana de cambio de categoría cuenta todo esto antes de confirmar.

`test/cambio_categoria_test.dart`; `test/peso_test.dart` al día.

### 6. Quien viene de la UFC entra con ranking

"Si me echan de la UFC, en otras compañías que no me emparejen con unrankeds". Un contrato
nuevo te deja en un puesto según la diferencia con la mejor liga en la que has peleado al
menos dos veces: desde la UFA, a la PFC en el #8, a la ACL en el #5, a Oktagen en el #3
(`rangoDeEntradaPorTrayectoria`). Como en la realidad: un veterano de la UFC llega a la PFL o
a la ONE con peleas de ranking.

### 7. En la UFC no hay récords negativos

"Se ven récords de NPC y de peleadores reales en negativo; eso no se ve nunca; que los echen
a otras compañías y vengan otros". En la base no había ninguno: salían con los años. Ahora el
cierre de año corta de la UFA a quien tiene más derrotas que victorias o tres seguidas fuera
del top 5, y van a la siguiente liga con su peso; sus huecos los cubren los fichajes, y la UFA
no ficha a nadie con récord negativo. En ocho años no queda ninguno y la UFA conserva más de
250 peleadores. `test/ufc_cortes_test.dart`.

### 8. El ligero y el pluma, con las promotoras que faltaban

"Añade todos los que salgan en Fight Matrix, en las ligas correspondientes". Quedaban fuera
582 ligeros y 666 plumas cuya promotora no estaba en el juego (solo 116 habían pisado alguna
vez una liga del juego). El jugador eligió crear las ligas que faltaban: las once donde pelea
más gente de Fight Matrix (de 25 a 47 cada una en los dos pesos), con nombres retocados como
las demás y el prestigio que da el nivel de su gente:

| Real | En el juego | Región | Prestigio |
|---|---|---|---:|
| Mangu | Mangol Pro League (MPL) | Asia Central | 22 |
| Alash Pride | Alasha Pride (ALP) | Asia Central | 23 |
| Naiza | Naizar FC (NZF) | Asia Central | 25 |
| Shooto Brazil | Shoto Brasil (SHB) | Brasil | 27 |
| Octagon | Octagram League (OCG) | Asia Central | 29 |
| Open FC | Opus Fight Club (OPF) | Rusia | 31 |
| Cage Fury FC | Cage Furor FC (CFF) | EE. UU. | 34 |
| Pancrase | Pankration Pro (PNK) | Japón | 36 |
| Ares FC | Aris Fighting Championship (ARS) | Francia | 39 |
| RCC | Rus Cage Championship (RCH) | Rusia | 40 |
| Brave CF | Bravura Combat Federation (BCF) | Golfo Pérsico | 46 |

Entran 150 ligeros y 171 plumas, y 97 que ya estaban en la base pasan a su liga real (su
última promotora): Richie Lewis, de LGA a la Cage Furor; Rafael Barbosa, a Pankration; Edgar
Sargsyan, de la ACL a la Rus Cage. Cada liga tiene de 11 a 30 peleadores reales por división,
un campeón y su top 15. La base pasa de 4.795 a 5.117 (`aplicar.py --solo-altas --mover-a`).

Su plantilla mínima es de 30, no de 50: con 50 se llenaban de inventados. La región nueva,
Asia Central, pone nombres a sus promesas.

### Límites, para no engañarse

- **Los campeones de las once ligas nuevas son el mejor por nivel**, no el de su último
  combate por el título: no se han leído sus carteles en Sherdog.
- **Siguen fuera 432 ligeros y 494 plumas** de Fight Matrix, de promotoras más pequeñas
  (Rkena, Gamebred, Eternal MMA, EFC Africa...).
- **El relevo** se frena, no se para: en seis años se retira un tercio de la base, porque
  en la base hay mucha gente de más de 30.
- **Los patrocinios** de la UFA no incluyen el pago de Venum por pelea: el juego no lo modela.
- **La partida guardada** pesa más con el mundo más grande: unos 1.315 KB (el límite del test
  es 1.500).

`test/ligas_nuevas_test.dart`: las once en el juego, con ligero y pluma reales, campeón y
top 15, y rivales en todos los pesos.

Fuentes: [pagos de Venum en la UFC](https://www.essentiallysports.com/ufc-mma-news-find-out-the-new-increased-incentive-pay-for-the-ufc-roster-under-the-brand-new-contract-with-venum),
[patrocinio de peleadores en el Reino Unido](https://officialathletes.lovable.app/sponsor-mma-fighters-uk),
[estudio de la Universidad del Fraser Valley](https://blogs.ufv.ca/health/mma-fighters-put-their-bodies-through-the-wringer-to-tip-the-scales-for-competition/),
[auditoría de cambios de categoría](https://agentmma.com/mma-lab/ufc-weight-class-change-win-rate).

## Peso por peso: wélter, primera pasada entera (noviembre de 2026)

El jugador: "ahora vamos con el peso wélter, igual que los otros dos, añade el máximo, reales
los peleadores y no te olvides de los españoles". Mismas herramientas (`tool/ligero/`, con
`welter` de segundo argumento; lo propio del peso en `tool/ligero/welter.py`) y mismas reglas
que el ligero y el pluma. La pasada de los españoles ya había metido el circuito español; esta
mete el resto.

**El wélter pasa de 505 a 1.194 peleadores** y la base, de 5.117 a 5.805 (con los 31 ligeros
y plumas del arreglo de abajo). La UFA del wélter, de 36 a 94.

### Fuentes

- **Fight Matrix**, división 4 (1-11-2026): 1.226 wélteres con su ficha, y el historial de
  los 561 cuya última promotora no está en el juego (`fm_historial.py`).
- **Sherdog**: la ficha de 739 de ellos (récord, edad, KO y sumisiones), la búsqueda de los
  155 de la base sin fuente (`rastro.py`) y los carteles de títulos desde 2024.
- **ufc.com**: el top 15 oficial del 10-11-2026 y el campeón, Islam Makhachev.

### Lo que cambia

| | Peleadores |
|---|---:|
| Altas profesionales, en su última promotora o en la última del juego que pisaron | 658 |
| Récord o edad al día | 330 |
| Sin Fight Matrix, al día con su ficha de Sherdog (Li Jingliang, 19-9 y no 23-12) | 59 |
| Pasan al wélter desde otro peso (Soldic, Christian Lee, Hermansson, Curtis, Sarnavskiy...) | 32 |
| Cambian de liga | 14 |
| Siguen fuera: desde 2023 no han pisado ninguna liga del juego | 378 |

Las altas van sobre todo a la ACA (55), la LFA (54), la UFA (41), Cage Fury (37), la PFL (36) y
Cage Warriors (31). **Las ligas de noviembre tienen ya wélter**: Brave 30, Open FC 25, Octagon
23, RCC 17, Mangu 13, Shooto Brasil 12, Alash Pride 12, Ares 10, Naiza 8.

- **Campeones**, de su última pelea profesional por el título: Makhachev (UFA), Thad Jean (PFL),
  Tye Ruotolo (ONE, que le ganó el cinturón de las 170 libras a Christian Lee el 6-11-2026),
  Myrzabekov (ACA), Bartosiński (KSW), Gogoladze (Oktagon), Sarnavskiy (AMC, que subió del
  ligero con este título el 4-11-2026), Jun Seo Choi (Black Combat), Ibuki Shimada (DEEP),
  Kraska (FNC), Dilano Taylor (Fury), Mulatebieke Aili (JCK), Fabricio Jonas da Silva
  Martins (Jungle Fight), Tae Young Yoon (Road FC) y Sumimura (Shooto). Los cinturones de
  2026 de Cage Warriors, FNC y Fury eran amateur (sus ganadores son 0-0): cuenta el último
  profesional. Vacantes, porque su campeón pelea ya en otra parte: Cage Warriors (Sean Clancy
  Jr. ganó en la Contender y firma con la UFA), Hexagone y la LFA (Tandia y Piersma pelean en
  la PFL) y los UAE Warriors (Boynazarov, en Mangu).
- **Un campeón inventado**: André Fialho era el campeón de WOW en la base y nunca peleó allí;
  sus últimas peleas son en Ice Cage (Finlandia) y en Ares, y va a Ares.
- **La escala**: la UFA del wélter tiene 82,3 de media en toda la plantilla, frente a 80,0 en el
  ligero. Su top 15 sale más alto (91 frente a 85): en Fight Matrix el wélter de la UFC tiene
  más puntos arriba. DEEP bajó 16 puntos (estaba muy por encima de su sitio).
- **Homónimos**: el David Martinez del gallo de la UFA (14-1) no es el del wélter de la PFL
  (17-6), ni el Isaac Moreno amateur del mosca de la AFL el 9-0 de la Contender
  (`no_cambiar_peso`). Al revés, 28 sí eran la misma persona con un récord inventado en la
  base (los de la PFL, Li Jingliang, Rustam Khabilov; veteranos como Norman Parke, 32-7, o
  Hayato Sakurai, 38-13): `mismo` vale ahora también para los saltos de récord grandes.
  "Rae Yoon Ok" de Fight Matrix es Ok Rae Yoon, que ya estaba (`duplicados.py`).
- **Los españoles**: siguen los 247 del circuito de la pasada anterior (185 amateurs en la AFL).
  Enrique Marín, cuya última pelea es en la Brave, pasa allí.

### Un fallo que venía de antes, también en el ligero y el pluma

`cruzar.py` perdía a 101 wélteres de Fight Matrix de promotoras que sí están en el juego: Sherdog
escribe sus carteles como "CFFC 158", "HXMMA 47", "ARES 44", "Fight Nights" o "Deep - 130",
los patrones no los reconocían, y quien se quedaba sin liga por sus carteles de Sherdog
desaparecía también de lo de Fight Matrix. Ahora los patrones los reconocen y quien no tiene
liga por Sherdog sigue con lo de Fight Matrix. Con el arreglo, **14 ligeros y 17 plumas más**
(`aplicar.py --solo-altas`), casi todos de Cage Fury.

### Límites, para no engañarse

- **Los campeones de las ligas de noviembre y de las vacantes** son el mejor por nivel.
- **Siguen fuera 378 wélteres** de promotoras más pequeñas (Tuff-N-Uff, Eternal MMA, Yuzhniy
  Rubezh, A1 Combat...).
- **Quien comparte nombre** con alguien de otro peso no entra (el juego no admite dos con el
  mismo nombre): el David Martinez del wélter, el Isaac Moreno de la Contender.
- **Veteranos**: la base empieza con un 5,4% de 38 años o más (99 en el wélter, gente real en
  activo); en diez años simulados baja al 3,2%. El test pedía menos del 3% y ahora pide 3,5%.

`test/peso_welter_test.dart`: tamaño, campeones, top 15 de la UFA, rankings, récords, la escala
del ligero, quien pelea ya en otra parte, los homónimos, las ligas de noviembre y el circuito
español.

## El torneo amateur que no volvía

Visto en el emulador: quien rechazaba la invitación al IMAF se quedaba parado para siempre (siete
meses de juego sin una oferta), porque un amateur sin torneo no avanza y la invitación no volvía.
Ahora vuelve pasado el castigo de rechazarla (`test/imaf_rechazo_test.dart`). Y la tarjeta del
torneo ya no dice "$0 por pelear": dice que es amateur y sin bolsa.

## La mesa de negociación (noviembre de 2026)

El jugador: "pon una mesa de negociaciones como la de Draft to Glory, detallada y que se
pueda negociar el contrato, muy realista". Antes un contrato era "N peleas a X por pelea",
mitad por pelear y mitad por ganar, y se firmaba o se rechazaba.

### Lo que se firma (`lib/negociacion.dart`, `Contrato`)

Los términos de un contrato de MMA de verdad, y cada uno hace algo en el juego:

| Término | Qué hace | La UFA abre con | El regional abre con |
|---|---|---|---|
| Bolsa por pelear | Se cobra ganes o pierdas | La mitad | El 60% |
| Bonus por ganar | Solo si ganas | La otra mitad | El 40% |
| Prima de firma | Pago único al firmar (menos la comisión del agente) | Solo al campeón | Nada |
| Subida por victoria | Bolsa y bonus suben tras cada victoria del contrato | +15% (el 12/12 que pasa a 14/14) | Nada |
| Peleas | Menos: antes libre; más: más seguridad | Las de la oferta | Las de la oferta |
| Taquilla | % de las entradas que vendes (seguidores, nombre, en casa) | No hay | 8% |
| Puntos de PPV | Sin puntos no hay parte del PPV aunque encabeces | 1 al campeón, 0 al resto | No hay |
| Marca oficial | Solo en la UFA: paga por pelea según la veteranía (Venum, 4.000 a 21.000; 32.000 al aspirante, 42.000 al campeón) | Fija, no se negocia | — |
| Cláusula de campeón | Si acabas el contrato con el cinturón, se alarga una pelea más cada vez | Con ella | Sin ella |
| Negociación exclusiva | Si dejas ir la renovación, esos días no te llama nadie más | 90 días | Ninguna |
| Viaje de tu esquina | Vuelo y hotel de los dos de tu esquina cuando peleas fuera | Paga uno | Lo pagas tú |
| Pruebas médicas | Analíticas, electro, ojos y resonancia antes de cada pelea (150-500) | Las pagas tú | Las pagas tú |
| Seguro de lesiones | El fisio y el médico de las lesiones entrenando (20-50 al día de baja) | Con seguro | Sin seguro |
| Tus marcas en la jaula | Si no pueden salir, tus patrocinios pagan un 80% o un 90% | Marca oficial | Libres |

Entre las grandes (prestigio 72 o más) y el regional hay un escalón intermedio: subida del 6%,
3% de taquilla, 30 días de exclusiva. Las grandes que no son la UFA ponen cláusula de campeón,
60 días, pagan el viaje de uno de la esquina y limitan tus marcas.

### La mesa (`Mesa`, como la de Draft to Glory)

- **Rondas y humor**: cuatro rondas (tres en el primer contrato). Cada propuesta resta humor
  a la promotora (8 más lo que te pases); si llega a cero, se levantan y retiran la oferta.
  Si se acaban las rondas sin acuerdo, queda su última oferta y decides tú.
- **Tu palanca** (5-95): récord, racha, si vienes de perder, tu puesto (la mitad si es de una
  liga mucho más pequeña), tu nombre para esa liga, seguidores, tu agente, si la promotora
  está contenta (renovación) o te quiere fichar, si tienes colchón de dinero o lo necesitas, y
  la edad. En el primer contrato, como mucho 25 y no se levantan. La pantalla enseña cada
  motivo con su peso.
- **Los topes**: lo que la promotora concede en cada término con tu palanca, medidos siempre
  sobre la oferta de apertura (sobre la última contraoferta subían cada ronda). Y un techo de
  lo que puede pagar por pelea, tengas la palanca que tengas: el doble de la apertura en la
  UFA, una cuarta parte más en el regional.
- **El dinero cuenta junto**: a la promotora le cuesta la bolsa entera y la mitad del bonus
  (no siempre ganas). Pedir más bonus y menos bolsa no aprieta; al revés, sí.
- **El aviso antes de proponer**: cómo se lo tomarían, el humor que quedaría, la probabilidad
  de cerrar y qué pasa si insistes; y qué términos tensan la mesa. La mesa no tiene azar: lo
  que avisa es lo que pasa.
- **Pedir el máximo razonable** de un toque, **igualar su oferta**, **firmar su oferta tal
  cual** o **levantarte**.
- **Tu agente negocia por ti**: dinero, seguridad, libertad o al límite. Uno de élite o
  internacional pide justo por debajo de lo que dan y no rompe la mesa; uno local pide de más.
- La mesa va con la oferta y se guarda: salir y volver no devuelve el humor ni las rondas.

La tarjeta de la oferta enseña ya bolsa, bonus y lo principal del contrato, con el botón de
negociar. Lo firmado sale en la app de la promotora del móvil. Una partida de antes recibe al
cargar los términos de su liga (guardado versión 7).

### Fuentes

- La cláusula de campeón, que alarga el contrato mientras se tiene el cinturón (un año o tres
  peleas en la UFC), los 60 días de negociación exclusiva y el derecho a igualar ofertas:
  [Inside the Standard Zuffa Contract (Sherdog)](https://www.sherdog.com/news/articles/Inside-the-Standard-Zuffa-Contract-9734/amp),
  [The Champion's Clause (MMA Payout)](https://mmapayout.com/2009/09/07/the-champions-clause-an-mma-comparative/).
- La UFC paga el viaje del peleador y de uno de su esquina (más en las peleas por el título):
  [EssentiallySports](https://www.essentiallysports.com/ufc-mma-news-not-living-the-conor-mcgregor-lifestyle-jack-della-maddalenas-fundraising-controversy-get-backing-from-alexander-volkanovskis-camp).
- Las pruebas médicas las paga el peleador; el seguro de la UFC cubre los accidentes
  entrenando: [John Cholish (Bleacher Report)](https://bleacherreport.com/articles/1649483-john-cholish-explains-how-much-it-costs-to-be-a-ufc-fighter),
  [Las Vegas Sun](https://m.lasvegassun.com/news/2011/may/09/ufc-announces-new-insurance-plan-cover-fighters-du/).
- La taquilla en el regional, del 5 al 10% de lo que vendes:
  [MMA Plus](https://www.mmaplus.co.uk/round-up/ukmma/bamma/jai-herbert-responds-ticket-sales-bamma/),
  [Elite Sports](https://elitesports.com/blogs/news/how-much-do-amateur-mma-fighters-make-check-reality).
- Los pagos de Venum por pelea:
  [EssentiallySports](https://www.essentiallysports.com/ufc-mma-news-find-out-the-new-increased-incentive-pay-for-the-ufc-roster-under-the-brand-new-contract-with-venum).

### Límites, para no engañarse

- **El derecho a igualar** de la UFC (y de la PFL) no está: solo la negociación exclusiva.
- **No te cortan a mitad de contrato** tras una derrota, como puede hacer la UFC: se sigue
  decidiendo al acabar el contrato, como antes.
- **La comisión del agente** se lleva su parte de la bolsa y de la prima, no de la taquilla ni
  de la marca oficial.
- **Los números de la taquilla y los gastos** son estimaciones razonables, no datos de una
  promotora concreta: no hay una encuesta fiable de cuánto se cobra.

`test/negociacion_test.dart`: lo que abre cada promotora, la marca oficial, la palanca, que su
oferta y el máximo razonable se firman, que pedir el triple los levanta, que el aviso coincide
con lo que pasa, los topes, la cláusula de campeón, bolsa contra bonus, el primer contrato, el
agente, y que todo lo firmado se cobra y se guarda.

## Cuatro arreglos más (noviembre de 2026)

Los nombres siguen siendo los reales: el jugador los cambiará antes de publicar y guardará los
reales como un pack de la comunidad que se instala aparte, como el arreglo de nombres de
Football Manager (`tool/nombres/aplicadas.tsv` tiene cada cambio).

### La Contender no llama a quien viene de perder

"Es imposible que venga de perder y me ofrezca contrato para la DWCS, es bien raro". Quien va
a la Contender suele llegar con 8-1 o 10-2 y una racha. Ahora solo llama con dos victorias
seguidas como poco, cinco en la carrera y tres derrotas como mucho (`puedeIrALaContender`). Su
contrato no se negocia: es una pelea, con su rival y sus condiciones.

### Un poco más de grandes prospectos

"Que salir como gran prospecto sea un poco más probable; me gusta que sea difícil, pero que
salgan un poco más". El sorteo del talento al crear la carrera (`rollCareerPotential`): el
generacional pasa del 4% al 6% y el gran prospecto del 13% al 17%, a costa de los perfiles del
montón (correcto, del 34% al 31%; limitado, del 19% al 16%; de oficio, del 7% al 6%). Tres de
cada cuatro carreras siguen sin ser un prospecto.

Diciembre de 2026, otra vuelta: "que salga más, lo oportuno para que la gente se pique y quiera
hacer más carreras, que no se aburra", y luego "más generoso". Ahora: generacional 10%, gran
prospecto 27%, prometedor 28%, correcto 20%, limitado 11% y de oficio 4%. Más de una de cada
tres carreras sale crack y dos de cada tres de prometedor para arriba; el generacional sigue
siendo una de cada diez y un 15% sale limitado o de oficio, para que haya reto y ganas de repetir.
`test/progression_test.dart` vigila las tres franjas.

### La UFA, poco flexible al principio y generosa si ganas

"La UFC al principio que sea poco flexible; si vas ganando, que te suban". En la mesa, un
novato de la UFA (menos de dos peleas allí) tiene como mucho 20 de palanca, salvo que llegue
siendo campeón de una liga grande: la UFA apenas se mueve y no da prima. Y te suben de dos
maneras: la subida pactada tras cada victoria (el 12/12 que pasa a 14/14), y un **contrato nuevo
antes de tiempo** cuando encadenas tres victorias con ranking, una vez por contrato: cuatro
peleas y un 25% más por pelea (un 40% en el top 5, un 50% al campeón), negociable en la mesa.
Si no lo firmas, sigues con el tuyo, sin castigo.

### Patrocinios de la élite según tu sitio

"Nada de patrocinios de 20.000 siendo NR en la UFC". Con tres marcas grandes al 25% de su
tarifa, un sin ranking de la UFA cobraba unos 20.000 al mes. Un no clasificado de la UFC saca
unos pocos miles al año de marcas personales. Ahora, en las ligas grandes (prestigio 82 o más),
las marcas de élite ("solo campeones": Rolex, Hublot, Qatar...) llaman solo al top 5 y al
campeón; las del ranking (hasta Mercedes), a quien está en él; a un sin ranking, las de nivel
medio (hasta Under Armour). Y pagan menos: en la UFA, un 17% de su tarifa al sin ranking (era el
25%), un 30% del 6 al 15 y un 45% al top 5 (era el 80%); el campeón sigue en el 140%. Un sin
ranking de la UFA saca como mucho unos 4.000 al mes con las tres marcas, aunque sea famoso y
tenga buen agente. Las partidas guardadas bajan sus contratos al cargar (versión 8).

`test/contender_test.dart`, `test/progression_test.dart`, `test/negociacion_test.dart` y
`test/sponsor_value_test.dart`.

## Tres arreglos de la UFA (noviembre de 2026)

### El contrato nuevo, una vez por contrato

"Firmo cuatro peleas con la UFC y cada vez que gano me ofrecen un contrato nuevo". El contrato
antes de tiempo contaba la racha: el jugador firmaba el nuevo, seguía en racha y en la victoria
siguiente le llegaba otro. Ahora cuentan las victorias dentro del contrato de ahora (se ponen a
cero al firmar): tres en ese contrato, con ranking y alguna pelea por delante, y una sola oferta
por contrato. Con ocho victorias seguidas, dos ofertas, no seis.

### El top de la UFA, con recorrido

"No es normal que el número 3 de la UFC tenga récord de 4-1". Al ganar a alguien mejor
clasificado el jugador se quedaba su puesto, tuviera las peleas que tuviera: con dos victorias en
la UFA se podía ganar al #3 y ser el #3 con un 4-1. En la UFC de verdad el top 5 lo ocupa gente
con diez victorias o más (el que menos, Josh Hokit, 10-0, #4 del pesado) y el top 10, con ocho.
Ahora (`mejorPuestoEnLaUfa`), en la UFA:

| Puesto | Victorias en la carrera | Y en la UFA (el jugador) |
|---|---:|---:|
| Top 5 | 10 | 3 |
| Del 6 al 10 | 8 | 2 |
| Del 11 al 15 | cualquiera | cualquiera |

Vale para el jugador al ganar (un 4-1 que gana al #3 entra en el #11), para las peleas semanales
entre NPC y para el ranking del cierre de año, que ordenaba solo por nivel, racha y puesto. Solo
en la UFA: en la ONE, Rizen o la PFC hay clasificados reales con cinco o seis victorias.
Quien ya está por encima de su tope, porque llegó por otro camino (subió de categoría con su
cinturón), sigue subiendo como siempre. Un 12-2 que debuta en la UFA ganando al #1 entra en el
#11: le falta recorrido allí.

### La revancha del campeón dominante

"Si soy doble campeón o campeón con muchas defensas, si me quitan el cinturón es normal que me
den la revancha automática". Como en la UFC con los reinados largos: quien pierde el cinturón
después de tres defensas o más, o siendo doble campeón, tiene la revancha inmediata. Su siguiente
oferta es por el título contra quien se lo quitó, mientras siga siendo campeón; si lo pierde
entretanto, ya no hay revancha que dar. Mientras está pendiente no llegan peleas de última hora.
Se guarda con la partida.

De paso, un fallo que lo estropeaba: la pelea de una noche en otro peso (un 8% de las ofertas)
podía tocarle a quien iba por el doble cinturón, y le quitaba la pelea por el título. Ahora no
le toca a quien va por un cinturón, ni con la revancha pendiente.

`test/negociacion_test.dart`, `test/ranking_recorrido_test.dart` y `test/revancha_test.dart`.

## Revisión del ligero, el pluma y el wélter (noviembre de 2026)

El jugador: "repasa estos tres que ya hemos tocado, que esté todo correcto y no falten, sobre
todo, españoles". Herramientas nuevas en `tool/ligero/`: `revisar_espanoles.py` (los españoles
de Fight Matrix y del circuito de Sherdog, en activo, contra la base) y `revision.py` (aplica
un archivo de decisiones: `revision_noviembre.tsv`, con el motivo de cada una).

### Los españoles

- **No falta ninguno**: 256 en el ligero, 231 en el pluma y 201 en el wélter, contados en sus
  fuentes (bandera española en Fight Matrix, nacionalidad española en Sherdog, en activo).
  Los de la UFA, en su sitio: Ilia Topuria (ligero), Joel Álvarez (wélter), Aleksandre Topuria
  (gallo) y Daniel Bárez (mosca).
- **Dos que no habían entrado**: Paddy Rutledge (4-1) y Mattia Giordano (6-2), españoles del
  gallo de Cage Warriors. Con su nombre había en la base otra cosa (9-4 en el pluma de KSW,
  9-3 en la PFL, récords inventados), y la pasada de los españoles los tomó por homónimos.
  Ahora están ellos, con su ficha. Revisados los 232 españoles profesionales de todos los pesos:
  no hay más casos.
- **Abner Lloveras** pasa del wélter al ligero (Sherdog ya lo pone ahí), y Willmar Quirama
  queda en 4-0-1 (empató en WOW 33). Los 14 que siguen en un peso distinto del de alguna fuente
  están donde dice su ficha de Sherdog de hoy, o son amateurs de nombre corriente (Carlos García,
  Daniel Gómez...) que en la base son otra persona de otro peso.

### Las veladas recientes

Leídos de nuevo los carteles desde agosto de la AFL, WOW y el "Spanish Showcase" de Cage
Warriors (CW 212, 7-11-2026), y los anunciados (WOW 34 y 35, AFL 45). Entran los 16
profesionales que faltaban, en la liga del cartel y en el peso de su ficha (o del cartel, si
pelean a peso pactado): diez de CW 212, cuatro de WOW 34 y dos de AFL 45. Los demás que no
están son mujeres (el juego es de hombres) o amateurs de la Cage Warriors Academy de los Países
Bajos. Récords al día de los que pelearon (Kaique Modesto, Milton Afonso Cabral).

### Retirados que seguían en la base

Los 534 de los tres pesos sin Fight Matrix ni circuito, buscados en Sherdog: de los 114 con
ficha, 19 no pelean desde antes de 2023 y salen (Kazuo Misaki, 2012; Hayato Sakurai, 2016;
Magomedrasul Khasbulaev, #1 de la ACA, 2021; Chas Skelly, 2022...). Los rankings se cierran
con los siguientes.

### La UFA, al día

El top 15 oficial cambió el 11-11-2026: en el pluma, Allen y Yair Rodríguez se cambian el 6 y
el 7; en el ligero, Nolan y Moicano el 12 y el 13, y Grant Dawson entra por Beneil Dariush; en el
wélter, Medić y Amosov el 11 y el 12. Los campeones, los mismos (Volkanovski, Gaethje,
Makhachev).

### Límites, para no engañarse

- **De los 534 sin fuente, 420 no salen en la búsqueda de Sherdog**: no se sabe si siguen
  peleando. Se quedan.
- **Dos personas con el mismo nombre no caben**: el Luis Hernández profesional (6-1) que pelea
  en el circuito no entra, porque ya está el amateur.
- **Una pelea suelta en otro peso no mueve a nadie**: manda su ficha de Sherdog.

La base pasa a 5.802: el ligero, 1.622; el pluma, 1.408; el wélter, 1.189.

## Peso por peso: medio, primera pasada entera (noviembre de 2026)

El jugador: "ahora vamos con el peso medio, igual que venimos haciendo". Mismas herramientas
(`tool/ligero/`, con `medio` de segundo argumento; lo propio del peso en `tool/ligero/medio.py`)
y mismas reglas que el ligero, el pluma y el wélter.

**El medio pasa de 314 a 702 peleadores** y la base, de 5.802 a 6.176. La UFA del medio, de 34
a 91.

### Fuentes

- **Fight Matrix**, división 3 (1-11-2026): 693 medios con su ficha, y el historial de los 308
  cuya última promotora no está en el juego.
- **Sherdog**: la ficha de unos 460 de ellos, la búsqueda de los 151 de la base sin fuente y los
  carteles de títulos desde 2024.
- **ufc.com**: el top 15 oficial del 11-11-2026 y el campeón, Sean Strickland.

### Lo que cambia

| | Peleadores |
|---|---:|
| Altas profesionales, en su última promotora o en la última del juego que pisaron | 383 |
| Récord o edad al día | 146 |
| Sin Fight Matrix, al día con su ficha de Sherdog (Reinier de Ridder, 22-4) | 47 |
| Pasan al medio desde otro peso (Vicente Luque, Abubakar Vagaev, Jared Gooden...) | 13 |
| Cambian de liga (Jotko, a Oktagon; Shlemenko, a la ACA) | 9 |
| Retirados hace años que salen (Vladimir Mineev, 2021; Kiyotaka Shimizu, 2022...) | 8 |
| Siguen fuera: desde 2023 no han pisado ninguna liga del juego | 187 |

- **Campeones**, de su última pelea profesional por el título: Strickland (UFA), Johnny Eblen
  (PFL), Malik Abdurakhmanov (ACA), Piotr Kuberski (KSW), Krzysztof Jotko (Oktagon), Gustavo
  Sousa (Cage Warriors), Jake Woodley (LFA), Oton Jasse (Jungle Fight), Djani Barbir (FNC), Taiga
  Iwasaki (Shooto), Il Hak Oh (Black Combat) y Joan Arastey (AFL). Vacantes, porque su campeón
  pelea ya en otra parte o no pelea: Hexagone (Matthieu Letho Duclos, en la UFC), Fury (Adam
  Vigil, sin pelear desde 2024) y el Road FC (In Su Hwang ganó en la Contender). Los títulos del
  medio de WOW y DEEP de 2024-26 eran amateur. Tres campeones de la base estaban retirados
  (Mineev en AMC, Samoilov en M-2, Shimizu en Rizen): hace de campeón el siguiente.
- **Jotko** salía como "homónimo" porque la base le daba 26-8 en KSW y es 30-6: es él, el campeón
  de Oktagon. Lo mismo con otros 17 de nombre poco corriente y récord inventado o desfasado
  (`mismo`). Los que en Fight Matrix son novatos (1-1, 0-1) y los de nombre corriente (Magomed
  Magomedov, Gabriel Ramos) son otras personas y se quedan. El Gustavo Rocha amateur del gallo de
  la AFL no es el 6-3 de la LFA (`no_cambiar_peso`). "Park Jun-yong" del semipesado de Road FC era
  Jun Yong Park, el medio de la UFC (`duplicados.py`).
- **La escala**: la UFA del medio tiene 81,2 de media, frente a 80,0 en el ligero. WOW quedaba por
  debajo de la AFL (el renivelado subió a los profesionales de la AFL de golpe, porque los que
  tienen puntos son de los buenos): sus ocho profesionales, a su nivel del ligero (+2,9). La
  escalera queda UFA 81,2, PFC 78,4, KSW 74,4, ACA 73,9, Oktagon 73,0, Cage Warriors 69,5, WOW
  65,5, AFL 63,4.
- **Los españoles**: 65 en las fuentes y están todos (`revisar_espanoles.py`). Tato Primera, al día
  con Fight Matrix (20-16, tras FNC en octubre; Sherdog no lo encuentra).

### Límites, para no engañarse

- **Los campeones de las vacantes y de las ligas sin título reciente** son el mejor por nivel.
- **Siguen fuera 187 medios** de promotoras más pequeñas.
- **De los 151 sin fuente, 88 no salen en Sherdog**: no se sabe si siguen peleando.
- **La partida guardada** pesa más con el mundo más grande: unos 1.560-1.600 KB (el test que la
  vigila pasa de 1.500 a 2.000 KB). Si los pesos que quedan la llevan por encima de 2 MB, toca
  comprimir el mundo al guardarlo.
- **El relevo de WOW** varía con la tirada: en seis años sigue un 49%, un 41% o un 48% de su gente
  según la semilla (antes del arreglo, un 40-43%). `test/relevo_test.dart` pide ahora un 40% en
  cada una y un 44% de media en tres.

`test/peso_medio_test.dart`: tamaño, campeones, top 15 de la UFA, rankings, récords, la escala y
la escalera de ligas, homónimos y repetidos, retirados y la cantera de la AFL.

## Huevos de Pascua (noviembre de 2026)

El jugador: "quiero poner algunos easter eggs; uno que me gustaría es que si te pones de apodo
«The Great» salgas como generacional". Se le propusieron veintiuno y los quiso todos (sin los tres
toques extra que se propusieron después). Lo que los reconoce, los textos y los logros secretos
están en `lib/huevos.dart`; los enganches, en `manager.dart`, `fight_engine.dart`,
`random_events.dart` y la UI, marcados con "Huevo de Pascua". Ninguno se anuncia en la creación.

### La creación

| Qué | Dónde | Efecto |
|-----|-------|--------|
| Apodo "The Great" | `rollCareerPotential` | Talento generacional siempre |
| Apodo "El Matador" | `aplicarHuevosDeCreacion` | +6 potencia; en la primera victoria, "España ya tiene otro Matador" |
| Apodo "The Notorious" | idem + `buildRandomEvent` | Carisma 99, +100.000 seguidores, -15 disciplina; el 60% de los eventos busca primero la polémica (provocación, entrevista, podcast, día de prensa) |
| Apodo "Rocky" | idem + `resolveProfessionalFight` | -5 a todo, +6 de techo; tras perder, la moral no baja de 50 |
| Apodo "The Iceman" | idem + motor | +6 barbilla, +3 potencia; sus KO acaban en "Frío como el hielo" |
| Gimnasio propio "Cobra Kai" | sparring | Rinde ×1,3 y lesiona ×1,5; lema «Golpea primero.» en la ficha del gimnasio |
| Nombre con "Ansgar" | `_primerContratoAfl` | El primer contrato de la AFL, un 50% más: "es de la familia" |

Los apodos no distinguen mayúsculas ni comillas y aceptan el artículo o no ("Matador", "El
Matador"). Un NPC con el mismo apodo no tiene premio: solo cuenta el del jugador.

### La jaula y la báscula

El reloj del motor va por minutos. Ahora se sortea el segundo del final dentro del minuto en que
cae (`FightEngine.segundoFinal`, nunca antes del segundo 5) y el método lo enseña: "KO (R1, 0:13)"
en vez de "KO (R1, 01:00)". También se guarda en el desenlace de una pelea interrumpida.

- **13 segundos**: KO en el primer asalto en 13 s o menos. Portada, +50.000 seguidores, +3 de
  reputación y logro secreto. Un 16% de los KO del primer minuto del combate.
- **Sobre la bocina**: final a partir del 4:56 del último asalto (un 7% de los finales del último
  minuto). Bono de actuación seguro, igual que el KO relámpago.
- **Venganza servida fría**: KO a quien te había ganado.
- **10-0 y 20-0**: noticia y logro secreto (sin derrotas ni empates).
- **Al gramo**: un 3% de los cortes que salen bien marcan el tope exacto (con tres decimales en el
  texto); escribe el nutricionista, o el entrenador si no hay.
- **El Panadero**: tres pesos fallados en la carrera (`pesosFalladosCarrera`, que no se olvida con
  los años como `fallosDePeso`). La prensa te pone el mote y la promotora te manda una báscula.

### El calendario y la carrera

- **Inocentadas**: el 1 de abril y el 28 de diciembre (el de los Inocentes en España, que se añadió
  porque el juego es español), dos titulares de broma en la prensa.
- **Turrón**: en Nochebuena, una vez al año, sin lesión ni semana de pelea. Una tableta son 1,2 kg
  en la báscula y +8 de moral; a dieta o con pelea firmada, un trocito (0,3 kg).
- **Cumpleaños**: se sortea al crear la partida (las de antes se quedan con el que sortea el
  constructor al cargar) y se ve en la ficha. Ese día, noticia y moral (+10 si hay pelea cerca);
  ganar a dos avances o menos del cumpleaños da un post propio y el logro.
- **Triple corona**: haber llevado el cinturón de la AFL, de WOW y de la UFA.
- **Retirarse campeón pasados los 40**: la pantalla de legado cambia el motivo por "Se va con el
  cinturón puesto".
- **Montaje de entrenamiento**: a la quinta derrota seguida, un evento con trompeta (sonido de
  subida de nivel y vibración fuerte). Si se acepta, ocho días en los que todo lo entrenado rinde
  el doble (la probabilidad se dobla antes del tope de 55).
- **Rey de la Calle**: con dos K.O.T.S., las noticias del torneo te llaman así para siempre.

### El vestuario

Siete toques seguidos (menos de 1,5 s entre uno y otro) al octógono del emblema en la ficha del
peleador abren el móvil en una app escondida, "Vestuario", que desde entonces se queda: golpes
lanzados y encajados, tiempo en la jaula, kilómetros corridos (4 a 9 por sesión), agua sacada en
la báscula, sesiones, pesos fallados y secretos encontrados, y unos créditos sin nombres. Se
propuso en la isla de la cámara del móvil; acabó en el emblema porque es un octógono de verdad,
que era lo que el jugador había dicho ("tocar 7 veces el octágono").

Los trece logros secretos salen en la app de logros, aparte y como "???" hasta conseguirlos. La
partida guarda los contadores nuevos sin cambiar de versión (todos tienen valor por defecto).

`test/huevos_test.dart` (30 casos) y `test/pantallas_360_test.dart` (el vestuario por los siete
toques y la retirada con el cinturón, a 360 dp).

## Peso por peso: mosca, gallo, semipesado y pesado, y la revisión de los ocho (noviembre de 2026)

El jugador: "arregla, añade y corrige los pesos que faltan por repasar, uno a uno,
pacientemente, como hemos hecho antes; después fíjate que estén todos los españoles (Artur
Kurtaev, Basco...). Por último revisa uno por uno y tranquilamente todos los pesos, que todo
esté correcto y haya el máximo de peleadores posibles en todas las compañías".

**La base pasa de 6.176 a 11.659 peleadores.** Tres pasos: la pasada entera de los cuatro pesos
que faltaban (hasta 7.728), los españoles que no salían en ninguna fuente (12) y quien pelea en
las promotoras del juego desde 2025 y no estaba (3.919).

| Peso | Antes | Tras su pasada | Ahora | UFA |
|---|---:|---:|---:|---:|
| Mosca | 304 | 761 | 1.362 | 29 → 63 |
| Gallo | 471 | 1.198 | 1.916 | 35 → 99 |
| Pluma | 1.408 | 1.422 | 2.155 | 102 |
| Ligero | 1.622 | 1.628 | 2.279 | 107 |
| Wélter | 1.179 | 1.179 | 1.704 | 93 |
| Medio | 702 | 699 | 1.029 | 89 |
| Semipesado | 257 | 425 | 623 | 29 → 55 |
| Pesado | 233 | 416 | 591 | 26 → 56 |

### 1. Los cuatro pesos que faltaban

Mismas herramientas y reglas que el ligero, el pluma, el wélter y el medio; lo propio de cada
peso, en `tool/ligero/{mosca,gallo,semipesado,pesado}.py` y `manual_<peso>.tsv`.

- **Fuentes**: Fight Matrix, divisiones 8, 7, 2 y 1 (número del 1-11-2026: 850 moscas, 1.376
  gallos, 374 semipesados y 418 pesados con su ficha); Sherdog, unas 2.000 fichas de la búsqueda
  y el rastro de los 557 de la base sin fuente; los carteles de títulos de 32 promotoras desde 2024
  (`titulos.py`); y ufc.com, el top 15 y el campeón del 12-11-2026.
- **Campeones**, de su última pelea profesional por el título, solo de hombres (los últimos
  títulos mosca de la PFL, Oktagon, DEEP Jewels y Jungle Fight, y varios del gallo, son
  femeninos). Mosca: Joshua Van (UFA), Joshua Pacio (ONE: su "paja" es de 125 libras), Tony
  Laramie (Rizin), Anatoliy Kondratyev (ACA), Zhalgas Zhumagulov (Oktagon), Nicolas Leblond (CW),
  Ryoga Arimoto (Shooto: cayó en el Road to UFC y sigue) y otros trece. Gallo: Petr Yan, Nawras
  Abzakh (PFL; Marcirley Alves, ganador del torneo de 2025, pelea ya en el pluma), Avazbek
  Kholmirzaev (ONE), Danny Sabatello (Rizin), Josiel Silva (ACA), Vitalii Yakymenko (KSW), Igor
  Severino (Oktagon), Miljan Zdravković (FNC; la base lo tenía en el pluma de KSW), Abdul Kamara
  (Fury; lo tenía en el mosca) y otros catorce. Semipesado: Carlos Ulberg, Corey Anderson, Muslim
  Magomedov, Bartosz Leśko, Makhmud Muradov (Oktagon; la base lo tenía en el medio), James Webb
  (CW; en la base, "James Webber") y ocho más. Pesado: Ciryl Gane ("Cyril" en la base), Vadim
  Nemkov, Anatoly Malykhin, Alikhan Vakhaev, Stefan Vojcak, Will Fleury (Oktagon; la base lo tenía
  en el semipesado) y diez más. Vacantes, porque su campeón pelea ya en otra parte (hace de
  campeón el mejor): por ejemplo, el mosca de WOW (Fabià Sintes está en la UFC desde septiembre) o
  el gallo de DEEP (Jinnosuke Kashimura, en Rizin). Muhammad Mokaev, campeón mosca de Brave, pelea
  en el gallo de WOW.
- **Un campeón sin puntos de Fight Matrix** entraba con nivel de peleador de circuito (56-64):
  Muhidin Abubakar, campeón de los UAE Warriors con 14-1, quedaba en 64 con la liga en 70.
  `aplicar.campeones_al_nivel` lo sube al de los cinco mejores de su liga, con su forma.
- **Nombres retocados** de la copia de abril, con sufijos inventados: "Gouki Nakanoda" es Goki
  Nakano, "Simon Suzukawa" Shimon Suzuki, "Kosei Suginoda" Kousei Sugino, "Marthin Hamlin" Marthin
  Hamlet, "Lukasz Brzezinski" Łukasz Brzeski (UFC). Otros eran duplicados de alguien que ya
  estaba: "Tom Aspinwall" (Tom Aspinall), "Sergey Spivan" (Serghei Spivac), "Patrick Routledge"
  (Paddy Rutledge), "Samuel Kristanek" (Samuel Krištofič). Y retirados con nombre cambiado:
  "Shogun Ruano" (Mauricio Rua), "King Moh" (Muhammed Lawal), "Minowa 3000".
- **Reales en el peso que no es**, según la clase de su ficha de Sherdog de hoy: Pavel Vitruk y
  Azamat Kerefov estaban de pesados (son pluma y mosca), Rashid Magomedov (26-6-1, ligero) de
  semipesado, Jack Shore (pluma de la UFC) de gallo en KSW; Johnny Walker, Vitor Petrino, Kennedy
  Nzechukwu, Ryan Spann y Alexander Poppeck suben al pesado de la UFC, y Reinier de Ridder al
  semipesado. Unos setenta, cada uno a su peso y a la liga de su última pelea. El "Super
  Heavyweight" de Sherdog (Pudzianowski) es pesado.
- **Retirados hace años** que seguían: 51 (Fedor Emelianenko, Kazushi Sakuraba, Jeff Monson,
  Takeya Mizugaki, Liam McGeary...), y Rodtang, de muay thai, con un 16-2 de MMA inventado.
- **Repetidos con el nombre al revés**, que Sherdog y Fight Matrix escriben distinto ("Song
  Yadong" y "Yadong Song", "Kang Ji Won" y "Ji Won Kang", "Zhang Mingyang", "Hu Yong", "Kwon Won
  Il"): `tool/ligero/al_reves.py` los caza en toda la base (mismas palabras y mismo récord).
- **Paul Craig** era el campeón del semipesado de KSW en la base; pelea en la UFC.

### 2. Los españoles

- **No falta ninguno de las fuentes**: `revisar_espanoles.py` en los ocho pesos, con las 1.891
  fichas españolas de Sherdog y la bandera española de Fight Matrix: 83 moscas, 180 gallos, 231
  plumas, 256 ligeros, 201 wélteres, 66 medios, 40 semipesados y 20 pesados, todos en la base.
- **Artur Kurtaev** (Sutemi MMA, amateur 1-2) está en el medio de la AFL con 0-0 profesional, y
  **Jesús Basco** en el wélter de WOW con 3-2, los dos al día con su ficha.
- **Por gimnasio**: `tool/ligero/gimnasios.py` recorre el buscador de Sherdog por asociación. Con
  los 237 gimnasios de los españoles conocidos (Sutemi, Union MMA, Circus Arena...) salen 1.983
  peleadores; de los 836 sin ficha, 12 españoles en activo que no estaban en ninguna fuente
  (Bentejui Santana 5-0, Cristo de León 4-0, Steven Almeida, amateurs de Neofight MMA...). Entran
  en la AFL. Los demás son extranjeros que entrenan en España, inactivos o mujeres.

### 3. El máximo de peleadores en cada compañía

Fight Matrix solo trae a quien tiene ranking: un debutante de Naiza, de JCK o de la Octagon
kazaja no salía en ninguna parte. `tool/ligero/carteles_altas.py` lee los carteles de las 33
promotoras del juego en Sherdog desde 2025 (10.147 peleas) y da de alta a quien falta:
profesional, con pelea desde 2025, en el peso de su ficha y en la liga del juego de su última
pelea. **Entran 3.919**: Octagon 449, Alash Pride 393, Naiza 277, ACA 246, LFA 189, Cage Warriors
182, Shooto 173, DEEP 173, OFC 168, Fury 156, Jungle Fight 148... Todas las compañías crecen
salvo M-2 (M-1 no tiene carteles recientes), la liga africana y WOW y la AFL, que ya estaban
completas.

- **Las mujeres**: Sherdog no dice el sexo, y la lista de nombres de `mujeres.py` no reconocía los
  japoneses, chinos ni kazajos. Tampoco servían los grupos de rivales: un cartel mal emparejado
  une a hombres y mujeres, y Lucia Szabova acababa en un grupo de 5.535. Se vota por rival
  directo, en varias rondas (es mujer quien tiene nombre de mujer, peleó en el peso átomo o ya se
  conocía, y quien tiene más rivales mujeres que hombres conocidos), con la lista de nombres
  ampliada y unas treinta semillas revisadas a mano (Sora Sugiyama, Sukai China, Malgorzata
  Popowicz, Altynay Mergenbay...): 746 mujeres fuera.
- **Su nivel**: sin puntos de Fight Matrix, generar.nivel les daba nivel de circuito (56-64), y
  las 60 altas del pluma de la ACA hundían su media por debajo de Oktagon. Un debutante de la ACA
  no es de circuito; Fight Matrix aún no lo puntúa porque ha peleado poco. `nivel_altas.py` mueve
  el grupo de altas de cada liga y peso, con su forma, hasta 3 puntos por debajo de la media que
  tenía la división: la parte baja de cada liga, en su escala. La escalera de ligas de los tests
  se mantiene.
- Fuera los que no tienen récord que poner (un empate o un combate sin resultado: 17).

### Herramientas y arreglos

- Nuevas en `tool/ligero/`: `listas.py` (qué buscar y bajar entre un paso y otro), `parecidos.py`
  (el mismo con otra grafía: "Sumudaerji" / "Su Mudaerji"), `al_reves.py`, `gimnasios.py`,
  `carteles_altas.py` y `nivel_altas.py`.
- `aplicar.py`: `campeones_al_nivel`; los campeones y el top de la UFA se comparan sin tildes (el
  de KSW se escribe "Leśko" en la base y no subía); una ficha de otro peso es otra persona en los
  sin fuente; fuera los profesionales sin récord (Santiago Valencia Mondragon, debutante de Rizin,
  entraba 0-0).
- `rastro.py` busca también sin tildes: el buscador de Sherdog no encuentra a "Attila Végh" ni a
  "Rafał Kijańczuk", y sí a "Attila Vegh". `sherdog.py buscar` ya no se cae con un récord vacío.
  `cruzar.py` tomaba "AFL 4 - Arequipa Fight League" (Perú) por la Ansgar.

### Límites, para no engañarse

- **Los campeones de las vacantes y de las ligas sin título reciente** son el mejor por nivel.
- **De los 557 sin fuente de los cuatro pesos, unos 320 no salen en Sherdog**: no se sabe si
  siguen peleando. Se quedan, como en los demás pesos. Entre ellos quedan nombres con pinta de
  inventados en M-2, AMK y Road FC.
- **Las altas de los carteles** llevan el nivel de la parte baja de su liga, no el suyo: a quien
  destaque lo pondrá en su sitio Fight Matrix en la próxima pasada.
- **Alguna mujer puede colarse** entre las altas si ni su nombre ni sus rivales la delatan.
- **WOW pierde entre 2,9 y 3,1 puntos en veinte años simulados** (cubre sus huecos con los
  profesionales reales de la AFL): `test/world_sim_test.dart` le da un margen de 3,5; a las demás,
  3.

Tests nuevos: `test/peso_mosca_test.dart`, `peso_gallo_test.dart`, `peso_semipesado_test.dart` y
`peso_pesado_test.dart` (tamaño, campeones, top 15 de la UFA, rankings, récords, escala y
escalera de ligas, nombres y repetidos, retirados).

## Últimos arreglos antes de publicar (noviembre de 2026)

"Mejora el móvil y las redes sociales, número de seguidores más realistas, mejores noticias de
prensa como en BeStar Football y botón de atrás en el móvil; la cruz de salir queda muy fea.
Que al crear una carrera puedas elegir un peleador que ya existe, buscándolo por nombre. Que los
peleadores tengan proyección: no me vale que uno aparezca en la IRC con 4-1 y 95 de media.
Cambia los nombres un poco, como estaban antes, y los reales guárdalos como paquete de la
comunidad, con las compañías igual. Y mira el sistema de paquetes de BeStar."

### El móvil

- **Barra de navegación propia** abajo, como la de un teléfono: Atrás (sale del panel, vuelve
  una pantalla dentro de la app abierta o guarda el móvil), Inicio del móvil y Guardar el móvil
  (flecha hacia abajo). Sustituye a la cruz de la barra de estado; el botón Atrás del sistema
  hace lo mismo que el de la barra. La hora del juego (día y mes) va arriba a la izquierda.
- **Inicio del móvil con resumen que se toca**: seguidores (abre Redes), marcas, próxima pelea
  (Agenda) y la última noticia en dos líneas (Prensa).
- `PhoneHubScreen.abrirApp(context, id)` abre otra app desde dentro de una.

### Seguidores y redes

Antes cualquier cosa daba miles de seguidores a cualquiera. Ahora:

- **Lo que se gana escala con lo que ya tienes** (`Fighter.gainFollowers`): el valor nominal se
  multiplica por `sqrt(seguidores / 150.000)`, entre 0,06 y 3. Un amateur con 600 gana decenas;
  una estrella con millones, decenas de miles.
- **Un objetivo según dónde peleas** (`Manager.seguidoresObjetivo`): `1.200 · e^(0,044 ·
  prestigio)` por el puesto (campeón, top 5, top 15, sin ranking), el récord, el carisma, los
  títulos y la prensa. Cada mes los seguidores se acercan a ese objetivo poco a poco, y cada
  pelea los mueve según el resultado (`_seguidoresTrasPelea`).
- Una carrera nueva empieza con 300-700, no con miles.
- **Cuentas inventadas** (`lib/medios.dart`): los medios del juego (Última Hora MMA, La Jaula,
  Octágono, Cuerpo a Cuerpo, Golpe Bajo, Récord MMA, Cage Report, Arena TV y Crónica
  Local), un periodista de exclusivas, un pódcast, un analista y el
  presidente de la UFA. Sustituyen a las cuentas reales que había (ESPN, Helwani, Rogan,
  Tapology, Sherdog). Los me gusta salen de los seguidores de quien publica (`meGustaDe`).

### Prensa, como en BeStar

`lib/prensa.dart` y `lib/widgets/prensa_ui.dart`: cada noticia tiene medio, firma, importancia
(1 a 5), antetítulo, titular, entradilla, cuerpo, cifras y lo que dicen otros medios. La crónica
de cada pelea (`cronicaDePelea`), la previa al aceptar una (`previaDePelea`), los fichajes y las
breves, que salen de las noticias de siempre. La app Prensa tiene portada (la más importante de
las últimas), lista y página de noticia; el globo de la app cuenta las no leídas. Se guardan las
últimas 60 (`kNoticiasEnArchivo`).

### Elegir un peleador que ya existe

Al crear la carrera, "¿Cómo empiezas?": crear el tuyo (recomendado, es la gracia del juego) o
elegir uno de la base con un buscador por nombre (sin acentos, hasta 40 resultados). Con
`Manager.empezarConPeleadorExistente()` el elegido empieza donde está: en su liga, con su puesto,
un contrato de tres peleas, su cinturón si es campeón y los seguidores que le tocan. Uno de la DWC
empieza como agente libre; uno sin peleas, como cualquier amateur (Mundial Amateur). Sale de la
base para que no esté dos veces en el mundo, y conserva su número (al sacarlo, la liga cerraba
el hueco y la noticia decía "número 1" con el ranking poniéndolo segundo:
`Manager.respetarPuestoDelJugador`). Su reputación en prensa va con su liga y su puesto: un top 5
de la UFA no empieza "emergente". `test/peleador_existente_test.dart`.

### Proyección

La causa del "4-1 con 95": las divisiones con menos de quince peleadores con ranking se
rellenaban con peleadores inventados calibrados a la escala antigua (hasta 95 por atributo).

- **El relleno entra al nivel de su división** (media de la división, o de la liga, menos 3,
  ±3; atributos entre 35 y 92) y con récords que tocan al prestigio de la liga. Antes de
  inventar a nadie se suben los reales sin ranking de esa división.
- **Cada peleador tiene su techo** (`asignarProyeccion`, `proyectarBase`): siempre el mismo para
  el mismo peleador (sale de su nombre). Unos tienen mucho margen y otros casi nada. Nadie pasa
  de 96 (`kTechoDelMundo`).
- **Mejoran poco a poco** (`evolucionar`): hasta los 31 años, una parte del margen que les queda
  cada año (más de jóvenes), nunca más de 4 puntos por año. Las promesas nuevas también.
- `test/proyeccion_test.dart`: techos distintos, jóvenes que suben y veteranos que bajan, el
  relleno a su nivel y, tras diez años, nadie con seis peleas o menos en la élite.

**El mundo a veinte años, otra vez en equilibrio.** Con la mejora hasta los 31, la batería
completa encontró que la UFA subía 3,3 puntos de media en veinte años simulados (el tope es 3).
Medido año a año: la UFA no ficha fuera, así que perdía más gente de la que reponía (de 664 a
317) y se quedaba solo con la élite; y la PFC y la ACL subían casi 3 porque los fichajes de fuera
llegaban con un techo de 3 a 6 puntos por encima de su división, que antes no alcanzaban.

- La UFA ficha primero de sus canteras, como siempre; si con eso no llega a tres cuartas partes de
  su plantilla, completa con hasta cuatro fichajes de fuera por división y año, que entran por la
  parte baja. Se queda en unos 450.
- Los fichajes de fuera llevan la proyección de cualquiera de su edad (`asignarProyeccion`).
- De los 27 a los 31 se gana oficio, pero menos (0,3 a 1,5 de margen, no 0,5 a 2,5), y las
  promesas crecen un poco menos (la cola alta sobre todo).

| Veinte años | UFA | PFC | ACL | Oktagen | Combate | WOW | AFL | Mundo |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| Antes | +3,9 | +3,7 | +3,2 | +0,8 | −0,3 | −1,8 | +0,1 | +0,7 |
| Ahora | +1,3 | +2,3 | +1,8 | −0,1 | −0,1 | −2,4 | −0,3 | +0,2 |

### Nombres retocados y el paquete de los reales

**La base se publica con los nombres retocados**, como en abril, y los reales van aparte en un
paquete de la comunidad (`paquetes/nombres_reales.json`), que no forma parte del juego.

- `tool/nombres/retocar.py cambiar` retoca la base: reutiliza el nombre de abril de 2.110
  peleadores (Ilia Topurava, Islam Makhanov, Tom Ashfield; menos los que solo cambiaban el
  nombre de pila, como Cyril Gane) y, para el resto, busca otro apellido real de la base que
  empiece igual (Soto → Sotelo, Park → Parker) o empalma el apellido con un final real que siga a
  las mismas letras (Figuer + edo), con la misma última letra para no mezclar idiomas. Ninguno
  coincide con un nombre real de la base ni con otro retocado. El apodo que lleva el apellido
  cambia con él. Escribe `tool/nombres/cambiados.tsv` (real, retocado, apodos) y el paquete.
- **Para peinar la base otra vez**: `retocar.py reales`, peinar con `tool/ligero`, y
  `retocar.py cambiar` (se niega a retocar una base ya retocada). `retocar.py paquete` rehace el
  paquete y `muestra` enseña unos cuantos al azar.
- **Las promotoras**: ya iban retocadas salvo una; la Ansgar Fighting League pasa a **Ansgard
  Fighting League**. El paquete trae los 38 nombres y siglas reales (UFC, PFL, ONE, RIZIN, KSW,
  ACA, la AFL de Ansgar…).
- `lib/nombres_reales.dart` (el mapa de abril con los reales) sale del juego: ahora es
  `tool/nombres/nombres_abril.dart` y solo lo leen las herramientas. Con él se va
  `Manager.ponerNombresReales`.
- Las cuentas del Mundial Amateur y del KOTS que coincidían con peleadores reales (Zelim
  Imadaev, Ruslan Magomedov, Michal Oleksiejczuk…) se cambian por nombres inventados.

### Paquetes de la comunidad

Es el sistema de BeStar Football (`draft_to_glory_flutter`, `logic/content_packs.dart`), que
funciona bien: lectura que nunca rompe el juego (JSON roto, formato ajeno, nombres con caracteres
que romperían el guardado o las claves `UFA_peso`, largos excesivos, entradas incompletas: todo
se explica y se descarta), vista previa antes de instalar (qué cambia, qué no existe en el juego,
qué choca), paquetes que se activan, se ordenan (manda el de más abajo) y se quitan, y los
cambios del editor por encima de todos. Lo que no hace falta aquí es su "aplicar y reiniciar":
este juego ya sabe renombrar una partida al cargarla (`nombreOriginal`,
`renombrarPeleadores`).

- `lib/paquetes.dart`: formato `mma-manager-pack` v1 (peleadores por su nombre en el juego, con
  nombre y apodo; promotoras por sus siglas en el juego, con nombre y siglas), `fusionarPaquetes`
  (sin nombres repetidos: el juego distingue a los peleadores por nombre) y `ServicioPaquetes`
  (guardado comprimido en las preferencias, descarga por https con tiempo y tamaño acotados).
- `lib/paquetes_screen.dart`, en Ajustes junto al editor: pegar un paquete, descargarlo de un
  enlace, activar, ordenar, quitar, y copiar los cambios propios del editor como paquete.
- `NameOverrides` lleva ahora la capa de los paquetes: `generateDatabase()` sale ya con los
  nombres que se ven (después de fijar el techo por el nombre del juego), los apodos se
  devuelven al quitar el paquete (`Fighter.apodoOriginal`, guardado en el mundo), y
  `League.siglas` son las siglas que se enseñan (`acronym` sigue siendo la clave interna).
  Las noticias, las redes, las traducciones (`t`) y las tarjetas de eventos pasan por
  `NameOverrides.textoVisible`: "la UFA" sale "la UFC" con el paquete puesto.
- **La partida guarda las ligas con su nombre de fábrica** (`ligaCanonica`/`ligaVisible`): una
  partida no depende de los paquetes que hubiera al guardarla.
- **Los tests corren con el paquete de los reales puesto** (`test/flutter_test_config.dart`, solo
  los peleadores), porque se escribieron con los nombres reales; lo que se publica se prueba sin
  él en `test/nombres_y_paquetes_test.dart`: ni un nombre real en la base, el paquete los cubre a
  todos, instalar y quitar, orden, editor por encima, guardado comprimido, una partida guardada
  con el paquete que se carga sin él, paquetes rotos y la pantalla.

### Límites, para no engañarse

- **Las partidas empezadas con los nombres reales** (solo existen en los móviles de pruebas)
  conservan su mundo con los reales; al rellenar plantillas pueden entrar los mismos peleadores
  con el nombre retocado. Una carrera nueva no tiene el problema.
- **Unos pocos retoques suenan forzados** (Cangianielano, Watanarte): salen del empalme cuando no
  hay un apellido parecido en la base. Los importantes son los de abril, hechos a mano.
- **Los textos ya guardados** (noticias, redes) se quedan con los nombres que tenían al
  escribirse; solo las siglas y los nombres de las promotoras se retocan al enseñarlos.
- **Un paquete cambiado con una carrera abierta** renombra las promotoras en el acto y a los
  peleadores la próxima vez que se carga la partida (la pantalla lo avisa).
- **La AFL va retocada como las demás** (decisión del jugador, 12-11-2026: "como estén las
  otras"): Ansgard Fighting League en el juego, la real en el paquete.

## El nombre y las marcas (13 de noviembre de 2026)

"Arregla el tema del nombre, que en todos lados ponga BeStar MMA; las marcas, cámbiales el nombre."

- **El juego se llama BeStar MMA** (escrito siempre así): pantalla de título, título de la app,
  etiqueta de Android, web (`web/index.html`, `web/manifest.json`, con descripción propia en vez de
  "A new Flutter project"), licencias, créditos, textos legales y `docs/store_listing.md`.
  `kNombreDelJuego` en `lib/main.dart`. No cambian el identificador de la app
  (`com.mmamanager.game`), el nombre del paquete Dart ni el formato `mma-manager-pack`: son
  internos. El icono sigue diciendo "MMA".
- **Ningún patrocinador lleva una marca real.** 44 nombres cambiados en `Manager` (Nike Fighting →
  Kinetik Fighting, Red Bull Athletes → Bisonte Energy Athletes, Rolex → Chronos, Puma → Pantera…)
  y las menciones a redes sociales reales en sus textos. Una partida guardada con un patrocinador
  de nombre antiguo lo conserva hasta que venza.
- **Visto al capturar para la campaña** (sin arreglar): en el cartel previo al combate, un apellido
  largo (Nurlanovich) se parte en dos líneas; y "Saltar al día de la pelea" dejó de avanzar a
  cuatro días del combate en una carrera de prueba.

## Realismo y profundidad: seis sistemas nuevos (19 de noviembre de 2026)

"Añádelo todo uno a uno y que se quede perfecto integrado." Seis piezas, cada una con su archivo
sin interfaz, su sección en `Manager`, su guardado y sus tests (`test/comision_test.dart`,
`test/realismo_test.dart`, `test/pantallas_realismo_test.dart`).

- **Suspensión médica** (`lib/comision.dart`). Había un campo `medicalClearanceWeeksLeft` que nunca
  se activaba; ahora es `suspensionMedica`. Tras un KO, 60 días; con la cabeza destrozada, 90; el
  segundo KO en un año o uno brutal, "hasta alta médica" (180 días, o 60 si pasas las pruebas
  neurológicas, que a veces encuentran algo). TKO por cortes 30, sumisión 14, y quien gana o
  pierde a los puntos con mucho daño, de 14 a 45. Mientras dura no llegan ofertas, y un callout o
  una revancha se ponen para después. Los rivales del mundo descansan cuatro meses tras un KO.
- **Antidopaje** (`lib/comision.dart`). Controles por sorpresa (la UFA cada dos o tres meses, las
  grandes de vez en cuando, las regionales pequeñas nunca) y tras cada pelea en las ligas de
  prestigio 25 o más. El resultado tarda semanas. Un ciclo (evento "Algo para recuperar", más
  frecuente con años, dos derrotas o la moral baja) entrena un 35% mejor y recupera antes, y da
  positivo al 85% mientras dura y menos según se va el rastro. Sin tomar nada, un suplemento
  contaminado puede dar positivo (más con una marca de suplementos o dieta de volumen). El
  positivo se decide: aceptar (rebaja de un cuarto) o recurrir (el contaminado se gana al 70%; el
  ciclo, al 10%). Trae la sanción (6 o 12 meses, el doble si reincide), la victoria sin resultado,
  multa del 20%, el cinturón, seguidores, prensa, promotora y, si fue a propósito, la mitad de
  las marcas.
- **Peleas con poco aviso.** Ya existían como evento; ahora la oferta de última hora puede traer a
  alguien por encima de ti en el ranking, la pelea queda marcada (−3% de forma por llegar sin
  campamento entero) y la promotora te lo agradece ganes o pierdas. En las últimas semanas el
  rival puede caerse: con sustituto (que llega sin campamento, −5% de forma) decides; sin él, se
  cancela y cobras la parte fija, como en las grandes.
- **La cabeza** (`lib/mente.dart`). `Fighter.dudas` (0-100): un KO deja 32 (45 si fue brutal), un
  TKO 14, una sumisión 8, una decisión 5, y dos derrotas seguidas suman. Ganar las deja en el
  40%, el tiempo las baja (el doble con psicólogo en tu gimnasio) y el psicólogo de la Clínica
  quita 15 por sesión. En el motor entran donde la moral, sobre la iniciativa: hasta −12%. Una
  racha de tres o cinco victorias suma un 2-3%. Las dudas de un rival se leen de su historial y se
  avisan en su ficha.
- **Dónde se pelea** (`lib/sede.dart`). Cada pelea tiene ciudad: la UFA y la PFC van de gira, las
  demás pelean en su región. En casa el motor te da un 2% y los jueces, solo en los asaltos que el
  primer criterio no separa, se dejan llevar por la grada; en casa de una liga regional, el de
  casa es el rival. Con cinco horas o más de diferencia hay jet lag (−4/−6 de cardio y −2 de
  striking) y por encima de 1.500 metros falta el aire (−8); llegar diez días antes cuesta dinero y
  los últimos entrenamientos rinden un 15% menos, pero quita el jet lag y deja la altitud en −3. Se
  aplica en el pesaje, como el corte, y se devuelve al terminar. La taquilla de casa mira tu país
  (`paisDelJugador`, España salvo con un peleador existente de una liga regional): la liga
  latinoamericana ya no cuenta como casa para un español.
- **El equipo** (`lib/equipo.dart`). Cada gimnasio tiene de 3 a 5 compañeros del mundo, siempre los
  mismos para el mismo gimnasio, de su región y del nivel de su categoría (tu gimnasio propio
  atrae a gente de tu país). Son sparrings gratis con el techo del gimnasio (en el del barrio no
  hay nadie de cinco estrellas), sus peleas llegan como momentos y un cinturón en el gimnasio sube
  la moral. Si la promotora te ofrece a un compañero, rechazarlo no tiene castigo; aceptarlo lo
  saca del equipo y lo deja de rival.

### Límites, para no engañarse

- El país de los rivales no existe en la base: en las ligas de gira nadie es "de casa" salvo tú.
- Los textos nuevos están en español directo (deuda de la tarea de traducción); el evento de la
  tentación sí va en los tres idiomas porque el catálogo lo exige.
- Medido con 2.000 peleas iguales (72 contra 72, táctica equilibrada): sin nada, A gana el 49,7%;
  en casa, el 53,6%; con las dudas de un KO (32), el 45,9%; con dudas fuertes (60), el 41,9%; sin
  campamento (−5% de forma, el sustituto de última hora), el 42,6%. Son empujones, no ventajas de
  nivel. No está medido en una carrera larga.

## Realismo, segunda tanda: nueve sistemas más (19 de noviembre de 2026)

"Hazlas todas una a una, que queden perfectas; la 5 en las promotoras que lo hagan, e incluso el
reality que da acceso a la UFC." Tests: `lesion_pelea_test`, `estadisticas_test`, `torneos_test`,
`boxeo_test`, `nacionalidad_test`, `vuelta_y_cara_test` y capturas en `pantallas_realismo_test`.

- **Lesiones en la pelea** (`lib/lesion_pelea.dart`). Cada minuto, cada uno puede romperse la mano,
  el pie o una costilla (de pie) o la rodilla y el hombro (en el clinch y el suelo), más los
  cuerpos de cristal. Con resistencia 70, cerca del 5% de las peleas que llegan al final. Se sigue
  peleando peor (golpeo, ritmo y aire); una rodilla para la pelea una de cada cuatro veces ("TKO
  (Lesión)", que no suspende ni quita barbilla). Después, baja de semanas o meses, médico y
  posible secuela. El dado de lesiones es aparte del de la pelea: con semilla, la misma pelea.
- **Estadísticas oficiales** (`lib/estadisticas.dart`). Golpes significativos conectados y
  lanzados, derribos e intentos, caídas, sumisiones y control, en cada `FightRecord` y sumados en
  la ficha (por minuto, precisión, defensa, derribos cada 15). Los lanzados salen de los
  conectados y una precisión deducida del golpeo, la forma y la lectura del rival; un derribo
  defendido cuenta como dos intentos (cadena). Medido: 38-55% de precisión de golpeo, como la UFC.
- **Elegir rival.** En el top 15 sin ser campeón, la promotora ofrece hasta tres: su propuesta, el
  salto (hasta cinco puestos por encima), la bolsa (el más mediático, +30%) y la cómoda (alguien
  por debajo, −10%). No cuando la pelea viene decidida (doble cinturón, revancha, otro peso).
- **Superpeleas.** Al campeón de una grande que ya ha defendido, a veces (18% de sus ofertas), el
  campeón de su peso en otra grande. Cinco asaltos, bolsa +60%, sin cinturón ni ranking; ganar da
  reputación, seguidores y prensa. Rechazarla no se castiga.
- **Torneos** (`lib/grand_prix.dart`). Solo en las que lo hacen: la temporada de la PFC (marzo, un
  millón) y el Grand Prix de Rizen (junio, 400.000). Ocho del peso sin el campeón, cuadro
  sembrado, las peleas del jugador son normales de su liga y las demás se resuelven por nivel.
  Rechazar una pelea del torneo es dejarlo; si caes o lo dejas, se pelea hasta el final sin ti.
- **La Casa de la UFA** (`lib/reality.dart`). En enero, a veces, casting para profesionales de
  21 a 32 años con 3 peleas fuera de las grandes. Pelea de entrada, cuartos y semifinal a dos
  asaltos sin récord (exhibiciones); la final, oficial en la UFA. Ganarla da contrato con la UFA;
  a un finalista se le ficha el 55% de las veces y a un semifinalista el 20%.
- **Boxeo** (`lib/boxeo.dart`). A una estrella de una grande (top 3, 400.000 seguidores) la llama
  el boxeo cada pocos años: doce asaltos contra un campeón inventado, por millones (la UFA se queda
  el 30%). Se simula asalto a asalto con otra fórmula: el golpeo de MMA vale menos y el cardio no
  llega. Medido: un 70 pierde casi siempre por KO; un 85 gana el 6% y cae por KO el 10%; un 92 gana
  una de cada tres. Récord de boxeo aparte.
- **Nacionalidad** (`lib/nacionalidad.dart`). Se deduce una vez y se guarda: por el nombre de pila
  (las culturas de `name_pools.dart`) y la región de la liga; en las grandes, si el nombre no lo
  dice, con el reparto de las grandes reales. El público de la sede es de quien es de allí, el
  cartel y el ranking enseñan el código de país y tu gimnasio propio atrae a compatriotas.
- **Volver de la retirada.** En la pantalla de legado, "Esperar una llamada": pasan uno o dos años
  de verdad (edad, declive, el mundo sigue) y, si tu nombre vende, llega una oferta de dos peleas.
  No con 40 años ni con la barbilla rota; a la tercera espera ya no llama nadie. Volver quita la
  carrera del salón de la fama hasta la siguiente retirada.
- **El cara a cara.** En la semana de pelea de las ligas con cámaras, una vez por pelea (más
  seguro con rivalidad, título o trash talk): plantar cara vende la pelea (+5% de bolsa), a veces
  acaba en empujón con multa del 10% y, rara vez, en tangana (multa del 20%; la comisión suspende
  la pelea una de cada cuatro). Menos disciplina, más tangana.

### Límites, para no engañarse

- La nacionalidad deducida falla con nombres que no están en las listas (con el paquete de los
  nombres reales, a veces se ve un "USA" donde no toca).
- Los textos nuevos están en español directo.

## Realismo, tercera tanda: nueve sistemas más y la carrera de entrenador (20 de noviembre de 2026)

"Hagámoslas todas con paciencia; la 8 muy completa, reusa todo lo que puedas y añade más."
Tests: `test/tanda3_test.dart` y capturas `tanda3_*` en `pantallas_realismo_test`.

- **Reglas de cada promotora** (`lib/reglas.dart`). ONI pesa por hidratación (no se corta agua; el
  límite sube un 5,5%; el campamento avisa de si llegarás), permite rodillazos al suelo y puntúa la
  pelea entera. Rizen: golpes al suelo, ring y pelea entera. DEPTH: ring. En el motor, los golpes
  al suelo suben el daño desde arriba y castigan el derribo fallido; el ring dificulta el derribo; la
  pelea entera suma la ventaja de todos los asaltos con el criterio y el error de cada juez. Medido:
  entre dos iguales sin ranking, ninguna regla mueve el reparto fuera del 42-58%.
- **Plan de pelea** (`lib/plan_de_pelea.dart`). Llevarle al suelo, hacerle correr, a por su barbilla o
  buscar la sumisión, eligiendo con sus números y los tuyos a la vista. Su punto más débil da hasta
  un +4,5% de forma (el segundo, la mitad), según con qué lo ejecutes y si lo has trabajado 12 días;
  su punto fuerte resta un 2%.
- **Cuotas** (`lib/cuotas.dart`). Con la curva medida del motor (3 puntos de nivel: 30%; 6: 17%;
  10: 5%), el público, las dudas, la racha y un 5% de margen. Ganar de tapado (2,50 o más) da
  reputación, prensa y seguidores; perder de gran favorito (1,35 o menos) cuesta.
- **Puja.** Con nombre, hasta tres promotoras a la vez: se mira cada una, decir que no a una deja la
  siguiente y tener otra que paga más es un motivo de la palanca en la mesa (+12; +6 si solo hay
  otras).
- **Libra por libra** (`lib/libra_por_libra.dart`). Top 10 de las grandes (prestigio 48 o más) por
  nivel, cinturón, puesto, racha y récord, en una página de Ranking. Entrar, subir y el número 1 son
  noticia; el número 1 va al palmarés.
- **Operarse o no.** La mano, la rodilla o el hombro de una pelea piden decidir: cirugía (+50% de baja,
  de 3.000 a 15.000 sin seguro, sin secuela) o rehabilitación (secuela un 60% más probable). En la
  Clínica se operan las crónicas.
- **Escándalos.** Fotos de fiesta, pelea en un bar o un mensaje polémico, cada uno con su decisión.
  Salen ~0,3% por avance, el triple con vida social y con poca disciplina; la mitad con 80 de
  disciplina. Multas, promotora, marcas que se van y seguidores.
- **Carrera de entrenador** (`lib/entrenador.dart`, `lib/elegir_pupilo_screen.dart`). Al retirarte,
  "Ser entrenador": eliges entre promesas de 18-24 años con pocas peleas (primero de tu país) viendo su
  techo. El pupilo pasa a ser el peleador de la partida y sale del mundo; lo suyo empieza de cero
  (contrato, marcas, rivales, sanciones, torneos) y lo tuyo se queda (dinero, gimnasio, negocios,
  equipo). Tu especialidad (lo que mejor hacías) sube hasta un 35% el entrenamiento de esa categoría,
  más un 10% de oficio; vas en la esquina si curas mejor que la contratada; la confianza sube con las
  victorias y baja con derrotas y sobreentrenamiento, y por debajo de 15 el pupilo se plantea irse.
  Tu establo (los compañeros de gimnasio) mejora contigo cada año y sus cinturones cuentan como
  tuyos. Sueldo mensual del gimnasio, entrenador del año, historial de pupilos y, al colgar la
  pizarra, entrada en el salón de la fama como entrenador. Cuando el pupilo se retira o se va, se
  elige otro.
- **Campeonato nacional** (`lib/nacional.dart`). En septiembre, a quien pelea por debajo de las
  grandes: los cuatro mejores de su país y su peso, semifinal y final oficiales (cuentan en el récord
  de los dos), 15.000 de premio y el título al palmarés.

### Límites, para no engañarse

- Ojo con medir el motor con dos peleadores ranqueados: la esquina del rival sale de su puesto y la
  tuya es la contratada, así que dos iguales con ranking no van al 50%. Es de antes y es a propósito.
- Lo de entrenador está probado con tests y capturas, no con una carrera de entrenador entera.

## El modo entrenador, a fondo (20 de noviembre de 2026)

"Sigue añadiendo y mejorando el modo entrenador, tan completo como el otro." Lo que tenía el peleador
y le faltaba al entrenador, y cómo queda (`test/entrenador_test.dart`, capturas `tanda3_*`):

- **Progresión.** Experiencia = peleas dirigidas + 6 por campeón + 4 por premio + 2 por pupilo. Ocho
  niveles (Ayudante, Entrenador, Entrenador jefe, Maestro); cada nivel da un método, el equivalente
  de las habilidades pasivas: lectura de rivales (plan ×1,5), gestión del peso (+0,2 a la ayuda con
  el peso), preparación física (+1 de recuperación y −20% de lesiones entrenando), psicología (dudas
  al doble de rápido y −30% de confianza perdida), esquina de élite (+6 de cura y aire), disciplina
  (+15% de obediencia), ojeador (mejores promesas y +2 de establo) y motivador (+50% de confianza y
  +5 de moral al ganar). Subir de nivel se avisa al cerrar la pelea.
- **Obediencia en la pelea.** El pupilo no siempre hace lo que dices desde la esquina: de 0,35 a 1,
  según la confianza, su disciplina y el método de disciplina. Cuando no hace caso pelea con la IA y
  la narración lo cuenta.
- **Los pupilos que se van siguen vivos.** Al dejarle ir (desde la ficha), o si se va a otro
  gimnasio, vuelve al mundo con su liga, su puesto y su cinturón. El que se retira entra en el salón
  de la fama como cualquier peleador.
- **El establo se gestiona.** App Equipo: fichar promesas (cupo de 2 a 8 según el nivel) y dejar ir.
  Te sigue si cambias de gimnasio.
- **Eventos de entrenador** (~1,2% por avance, con pausa entre decisiones): un gimnasio de élite te
  ficha de entrenador jefe (+1.500 al mes), un gimnasio grande tienta a tu pupilo (convencerle depende
  de la confianza y tu carisma), y un veterano del top 12 de una grande te pide que le entrenes (tu
  pupilo pasa a tu establo).
- **Edad y final.** El entrenador envejece; desde los 72 se habla de su sucesión y a los 76 cuelga la
  pizarra.
- **El carácter del pupilo**, por su disciplina y su carisma: rebelde (−8% de obediencia, la confianza
  se mueve un 30% más), disciplinado (se mueve un 20% menos), showman (más seguidores al ganar y cara a
  caras calientes) o trabajador.
- **Logros.** Desde la Esquina, Forjador de Campeones, Maestro y Entrenador del Año.
- **El menú** dice "Entrenado por…" en la tarjeta de continuar partida.
- **App Equipo** en el móvil (solo entrenando): nivel y experiencia, métodos, establo con fichajes y
  salidas, pupilos y campeones.

### Límites, para no engañarse

- Probado con tests y capturas; en el emulador no se ha jugado una carrera de entrenador (la partida
  de pruebas no está retirada y no se ha tocado).



## El descanso, los objetivos y los deberes, para los dos modos (20 de noviembre de 2026)

"Añade más cosas y hazlo más completo; lo que sirva para la carrera de tu peleador, añádelo también."
Tres sistemas que valen igual peleando que entrenando, y uno más para el establo
(`test/esquina_test.dart`, `test/objetivos_test.dart`, capturas `tanda4_*`):

- **El minuto de descanso** (`lib/esquina.dart`). Entre asaltos, la pantalla de la pelea pregunta qué
  hacer: respira (recupera aire, pero el asalto lo pelea más medido), a por él (rinde más y gasta
  aguante cada minuto), sin riesgos (el rival acierta menos, tú arriesgas menos) o ajuste (la lectura
  de la esquina: poco y gratis). La esquina sugiere una, marcada en dorado, según los asaltos que
  llevas y el aguante; si no eliges, o vas en automático, se hace la sugerida. Lo que rinde depende de
  la esquina contratada (en modo entrenador, la tuya con sus métodos). El rival hace lo mismo con la
  suya, que sale de su ranking con la misma escala que el taburete del motor: nadie gana por tener
  esquina, solo por tenerla mejor o elegir mejor. Entrenando, el pupilo puede asentir y no escuchar
  (la misma obediencia de la pelea). Dura un asalto.
  Medido en 1.500 peleas entre dos 72 iguales, aplicando siempre el mismo consejo: con la mejor
  esquina, respira 56%, a por él 52%, sin riesgos 52% y ajuste 53%; sin esquina, del 50% al 51%. La
  primera versión daba a respira un 77%: el aguante pesa mucho en el motor, así que respira da poco aire
  y cuesta forma. Solo lo usa la pantalla: el motor solo no habla en la esquina, y las medias
  calibradas contra la UFC no se mueven.
- **Objetivos de la temporada** (`lib/objetivos.dart`). Tres por año según dónde estás: el campeón,
  defender el cinturón; un top 5, ganar el cinturón; del 6 al 15, entrar en el top 5; sin clasificar,
  entrar en el top 15 o firmar con una liga mayor (nunca en la liga más alta). Se completan con ganar
  peleas, ganar antes del límite, pelear, acabar invicto (solo al cerrar el año) o llegar a unos
  seguidores. Fijados a partir de julio piden la mitad. Cada uno cumplido paga bolsas de tu liga (de
  0,3 a 1,5), reputación y moral; al cerrar el año, los pendientes se fallan y restan moral. Se miden
  con el historial del año (las peleas nuevas desde que se fijaron), el puesto, los seguidores y el
  prestigio de la liga. Entrenando, son lo que quiere tu pupilo: cumplirlos sube su confianza y tu
  experiencia (+2 cada uno), fallarlos la baja. Se ven en Inicio (una línea con el siguiente) y en la
  Agenda del móvil. Logro: Temporada Redonda.
- **Deberes tras la pelea** (`lib/deberes.dart`). Lo que la esquina vio que falló, a partir de cómo
  acabó y de las estadísticas oficiales: sumisión en contra → defensa de sumisión; KO en contra o más
  golpes recibidos → defensa de pie; dos derribos o más en contra → defensa del derribo; dos minutos más
  de control en contra → juego desde abajo; menos del 38% de precisión → precisión; menos del 30% en
  los derribos → entradas; ganar a los puntos → cerrar peleas. Una victoria antes del límite y sin
  fallos no deja deberes. Durante 12 avances (24 días), entrenar esas habilidades rinde un 35% más
  (marcadas con un libro en el gimnasio); con 4 sesiones se dan por hechos: +1 a cada una, moral y,
  entrenando, confianza. Si no, caducan. Logro: Buen Alumno (cinco hechos).
- **El récord del establo.** Las peleas de tu gente cuentan en tu carrera de entrenador (una de cada
  dos victorias, +1 de experiencia) y se ven en la app Equipo. Peleando, la victoria de un compañero
  da +1 de moral.
- **Avisos.** Objetivo cumplido o deberes hechos llegan como aviso del móvil (app Agenda) tras
  cualquier acción, y al cerrar una pelea, en el resultado.

### Límites, para no engañarse

- Probado con tests y capturas a 360 dp; en el emulador no se ha jugado todavía con esta tanda.
- Los objetivos se miden con el historial profesional: el amateur no tiene (el Mundial son tres
  peleas).
- El consejo de la esquina no lo aplican las simulaciones de los tests de carrera, que no pasan por la
  pantalla de la pelea.


## Llegada, récords, leyendas y el ahijado (20 de noviembre de 2026)

"Añade más así." Cuatro sistemas más para los dos modos (`test/tanda5_test.dart`, capturas
`tanda5_*`):

- **La puesta a punto** (`lib/llegada.dart`). La fatiga del día de la pelea ya cuenta en la jaula
  (antes solo abortaba el campamento a partir de 85): por debajo de 15, fresco (+1% de forma); hasta
  35, a punto; hasta 55, cargado (−2,5%); más, pasado de vueltas (−6%). Entra en la forma de la noche
  con el poco aviso y el plan (`castigoFormaJugador`). Con el método de preparación física del
  entrenador, el castigo es la mitad. En el campamento, una línea dice cómo llegarías hoy. Medido en
  600 peleas entre dos 72 iguales: fresco gana el 49%, pasado de vueltas el 41%.
- **El libro de récords** (`lib/records.dart`). Más victorias, más finalizaciones, más KO y más
  sumisiones entre los que pelean hoy en cada promotora, con su carrera entera (los retirados del
  mundo no guardan su desglose) y un mínimo para que cuente (8, 5, 4 y 3). Un récord se bate, no se
  iguala. La primera vez que se mira una liga solo se apunta quién los tiene; batir uno después es
  noticia, +3 de reputación, moral y, entrenando, confianza. Página "Récords de…" en Ranking. Logro:
  Para la Historia.
- **Leyendas de visita** (`lib/mentores.dart`). Las leyendas que el mundo retira cada año (las de
  `leyendasRetiradas`) a veces pasan por tu gimnasio (0,6% por avance, con la pausa entre decisiones)
  y ofrecen una semana de su especialidad, que sale de su nombre y es siempre la misma. Cuesta de 0,7 a
  1,2 bolsas de tu liga (más si fue campeón); sube dos habilidades de esa especialidad (+2 por debajo
  de 75, +1 por encima, nunca por encima del techo) y la moral. Entrenando, tú ganas un punto de visión.
- **Apadrinar a una promesa.** Con 29 años, un cinturón o 15 victorias puedes apadrinar a un chaval de
  25 o menos de tu gimnasio (botón en "Tus compañeros"). Cada mes mejora una stat principal (45%, hasta
  su techo o 90), sus victorias te suben la moral y su cinturón te da reputación. Cuando cuelgas los
  guantes es el primero que quiere que le entrenes, y empieza con 80 de confianza en vez de 60. Así el
  modo peleador deja preparado el modo entrenador. Entrenando, tu pupilo también puede apadrinar a
  alguien de tu establo.

### Límites, para no engañarse

- Probado con tests y capturas a 360 dp; no se ha jugado todavía en el emulador.
- Las leyendas solo aparecen cuando el mundo ha cerrado al menos un año (antes la lista está vacía).
- Los récords de los peleadores del mundo dependen de que sus KO y sumisiones se cuenten en sus
  peleas, que es lo que hacen la simulación anual y las peleas que corre el `Manager`.


## El informe del rival, la nota de la actuación y el tirón (20 de noviembre de 2026)

"Más cosas para más realismo y profundidad, que quede bien con la interfaz, nada cutre." Para los
dos modos (`test/tanda6_test.dart`, capturas `tanda6_*`, y la noche completa a 360 dp hasta la nota):

- **El informe del rival** (`lib/informe.dart`, pintado en `lib/widgets/informe_rival.dart`). Sustituye
  al consejo de una línea de la ficha del rival (la que se desbloquea con un anuncio): cómo gana (barra
  partida KO / sumisión / decisión con su porcentaje antes del límite), su forma (las cinco últimas),
  cómo ha perdido en las que se le conocen, su estilo, el choque de estilos con el tuyo (de pie, en el
  suelo y las defensas de derribo de cada uno) y lo que hay que saber, con su tono: finalizador, pega
  para dormir, peligro en el suelo, nadie le ha noqueado o le han noqueado, se apaga o crece en los
  asaltos largos, racha, edad, debutante. El historial detallado de los peleadores del mundo empieza
  vacío y se llena según pelean: hasta entonces, el informe sale de su récord y su racha, y lo dice.
- **La nota de la actuación** (`lib/actuacion.dart`). Del 1 al 10 con un decimal: ataque (cuota de
  golpes conectados, caídas, sumisiones), defensa (lo recibido y las caídas), control (tiempo encima y
  derribos) y final (cómo y en qué asalto). Ganar aprueba siempre (5,5) y perder nunca pasa de 6,8;
  quien termina la pelea no pierde nota por no controlarla. Medido en 800 peleas por cruce: entre dos
  72, media 5,5 (6,9 ganando, 4,2 perdiendo) y un 9 en el 0,3%; un 80 contra un 65, media 8. Se ve en
  el resultado con su desglose, en cada pelea del historial y como media y mejor nota en la ficha.
- **El tirón con el público** (0 a 100). Sube con las notas altas (+2,4 por punto por encima de 5,5),
  los finales (+3) y los cinturones (+12); baja con las derrotas (−4) y con cada mes después de cuatro
  sin pelear (−2). Por encima de 50, en una liga de prestigio 48 o más, se cobra en taquilla: (tirón −
  50) / 200 de la bolsa base, con el tirón que tenías al llegar a la pelea. El tirón inicial sale de
  los seguidores, el récord y el cinturón (también al empezar con un peleador existente o un pupilo
  nuevo). Tarjeta en la ficha con su nombre (Desconocido, Se le conoce, Tiene público, Vende
  entradas, Estrella) y, en el resultado, de cuánto a cuánto se ha movido y la taquilla. No cuenta en
  el amateur ni en las exhibiciones del reality.
- Entrenando, una nota de 8 o más sube la confianza del pupilo. Logros: Perfección (9,5) y Vende
  Entradas (85 de tirón).

### Límites, para no engañarse

- La nota y el tirón se calculan al cerrar la pelea en la pantalla: los simuladores de carrera de los
  tests no los aplican, así que la taquilla no está en las cuentas de `economia_test`.
- Probado con tests y capturas a 360 dp, incluida una noche entera por la pantalla real; no se ha
  jugado todavía en el emulador.


## El modo entrenador como carrera libre, y más profundidad (20 de noviembre de 2026)

"Sigue mejorando el modo entrenador, lo más completo posible; que se desbloquee como modo de juego
libre cuando lo hagas con la primera carrera, que ponga logro conseguido." (`test/tanda7_test.dart`,
capturas `tanda7_*`.)

- **El desbloqueo.** La primera vez que alguien se hace entrenador al acabar su carrera sale el aviso
  "Logro conseguido · Nuevo modo: Entrenador" (y el logro del mismo nombre). Queda guardado en las
  preferencias de la app (`AppPrefs.modoEntrenador`), no en la partida: vale para todas, aunque se
  borre la que lo abrió. Las partidas de entrenador de antes lo abren solas al cargarse.
- **La carrera libre.** En Nueva partida, "¿Cómo empiezas?" tiene una tercera opción: Carrera de
  entrenador, con candado y la explicación de cómo abrirla mientras está bloqueada. Tres pasos con el
  mismo estilo que crear un peleador: quién eres (nombre, apodo, edad de 30 a 62, nacionalidad), quién
  fuiste (ex campeón, veterano de la élite, peleador regional o nunca peleaste) y qué enseñas mejor
  (golpeo, lucha, sumisiones o preparación física, +10), y la dificultad (lo que aprovechan tus
  pupilos). Luego, "Tu primer pupilo", con la opción de volver al menú. El que nunca peleó tiene la
  mejor visión (90); el ex campeón, dos cinturones y más carisma.
- **La confianza inicial** de un pupilo nuevo depende de quién eres: 55 más 4 por cinturón como
  peleador, el carisma y 2 por campeón que hayas hecho (de 50 a 75). El ahijado sigue llegando con 80.
- **El vestuario.** Antes de la campana se elige la charla del primer asalto (los mismos cuatro
  consejos del descanso); la esquina rival también habla. Vale para los dos modos.
- **Lo que pide el pupilo**, según su carácter: el showman quiere cámaras en el campamento (seguidores
  y tirón, algo de fatiga), el trabajador quiere pelear ya (la promotora llama antes), el rebelde
  quiere entrenar a su manera (confianza a cambio de disciplina) y el disciplinado quiere planificar el
  año. Entran entre los eventos de entrenador, con la pausa entre decisiones.
- **El viaje de ojeo** (app Equipo): 3.000 cada cuatro meses; vuelves con cuatro de las doce
  promesas de 22 años o menos con más techo del mundo, las que la lista normal no enseña, para fichar
  en el establo.
- **Tu escuela.** Un pupilo que se retira contigo puede abrir su propio gimnasio (del 15% al 80%,
  según su visión y su disciplina): +3 de experiencia cada uno, en el legado de la app Equipo. Logro:
  Escuela Propia (dos).

### Límites, para no engañarse

- Probado con tests y capturas a 360 dp, con la fuente de los tests y con las reales; no se ha jugado
  en el emulador. El APK del emulador sigue siendo el de antes de estas tandas.


## El techo de los demás se descubre (20 de noviembre de 2026)

"El techo que no sea tan fácil de ver: que se vaya descubriendo; si no, coges a los mejores siempre."
(`lib/techo.dart`, `test/techo_test.dart`.)

- **Un rango, no un número.** El techo de un pupilo, una promesa o alguien del establo se ve como
  "techo 75-95". El rango siempre contiene el de verdad, pero no está centrado en él: cada peleador
  tiene su sesgo (sale de su nombre, siempre el mismo), así que el punto medio no lo delata (medido:
  en 400 promesas, menos de un 30% cae a dos puntos del centro). Nunca baja de su media de hoy ni pasa
  de 99.
- **Se estrecha al conocerle.** Sin conocerle, 26 puntos de ancho. Lo que se sabe va de 0 a 100: de
  entrada, tu buen ojo (10 más la mitad de tu visión de pelea por encima de 60, y 20 con el método de
  ojeador, hasta 60); un viaje de ojeo, +40 a cada promesa que traes; cada mes en tu establo, +5;
  cada mes de pupilo, +10; cada mes de ahijado, +8. Con 100 se ve el número exacto. Se guarda en la
  partida.
- **El ojeo elige por lo que pinta.** Ordena por el techo de cada uno más un error de hasta 8 puntos
  (menos con buen ojo): de media trae promesas mejores que el resto, pero alguna es un chasco.
- **Nada lo delata.** Los candidatos a pupilo ya no salen ordenados por su techo, sino por su media de
  hoy. En la ficha del pupilo, "Su techo, a ojo: entre X e Y" hasta que lo sabes.
- El techo de tu propio peleador sigue como estaba: el informe de los ojeadores lo cierra con las
  sesiones de entrenamiento.


## Mensajes, tu historia y la cartelera (20 de noviembre de 2026)

"Sigue mejorando y añadiendo cosas para más profundidad en los diferentes modos, para más
inmersión." (`test/tanda8_test.dart`, capturas `tanda8_*`.)

- **Mensajes** (`lib/mensajes.dart`, app del móvil con su globo de no leídos, que también suma al
  botón del móvil). Te escriben tras cada pelea tu madre (según ganes, te noqueen o seas campeón), tu
  entrenador (según la nota) y el rival (respeto o revancha, peor si ya erais rivales); al llegar una
  oferta, tu agente o la promotora; al firmar, el rival; en tu cumpleaños, tu madre. Entrenando, quien
  te escribe es tu pupilo. Bancos de frases inventadas; la misma persona no repite la última. Una fila
  por persona con lo último y los no leídos; la conversación, con la fecha de cada día. Se guardan
  los últimos 120.
- **Tu historia** (`lib/hitos.dart`): la línea del tiempo de la carrera, en la ficha (los tres
  últimos) y entera por años. Debut, primera victoria, primera pelea terminada antes del límite,
  cinturón, defensas, récords, actuaciones de 9,5, temporadas redondas, retirada, el día que te haces
  entrenador, cada pupilo y sus cinturones. Sigue de un modo a otro: es la tuya, no la del peleador.
- **La cartelera** (`lib/cartelera.dart`). Cada noche tiene nombre (UFA 311: el número sale de la
  liga y la fecha) y cada pelea un sitio: estelar (la que va a cinco asaltos, la misma regla de
  `asaltosDe`), coestelar (top 10 o 65 de tirón), cartel principal (top 15 o 45 de tirón) o
  preliminares. Más arriba, más ojos: las subidas de tirón valen ×1,4 en el estelar y ×0,6 en los
  preliminares, y las bajadas en el estelar ×1,2. Se ve en el cartel de Inicio (la noche y el sitio
  arriba; los días que faltan y la ciudad abajo), en la oferta y en el rótulo de la pelea.

### Límites, para no engañarse

- Probado con tests y capturas a 360 dp con las dos fuentes; no se ha jugado en el emulador.
- Los mensajes y la historia salen al cerrar la pelea en la pantalla (como la nota): los
  simuladores de carrera de los tests no los generan.


## La vida fuera de la jaula y la entrevista en la jaula (20 de noviembre de 2026)

"Sigue mejorando y añadiendo cosas." (`test/tanda9_test.dart`, capturas `tanda9_*`.)

- **La vida fuera de la jaula** (`lib/vida.dart`, solo peleando: entrenando, la vida es la del
  pupilo y no se toca). Por etapas, cada una con su decisión y su tiempo mínimo: conoces a alguien
  (4 meses sin pareja), os vais a vivir juntos (6 meses; 1.500 de mudanza), la boda (12 meses; del 4%
  de lo que tienes, entre 4.000 y 40.000) y un bebé (9 meses casados; hasta tres hijos, ocho meses de
  espera). Cada mes, 6% de que llegue la siguiente, con la pausa entre decisiones. La tensión en casa
  sube con los campamentos (+6) y el cansancio (+4 con 60 de fatiga) y baja con los meses tranquilos
  (−4); por debajo de 40, la moral se sostiene sola (+1 al mes); a partir de 70, crisis: una semana
  para vosotros (−45 de tensión, −25 de fatiga) o después de la pelea (30% de ruptura). Si el hijo nace
  con la pelea a cuatro semanas o menos: pelear igualmente (la cabeza en casa, 3% de forma menos esa
  noche) o aplazarla tres semanas (−8 de satisfacción de la promotora). Tu pareja te escribe tras
  cada pelea; la boda, la casa, los hijos y las rupturas entran en tu historia. Tarjeta "Fuera de la
  jaula" en la ficha. Los nombres son inventados.
- **La entrevista en la jaula** (`lib/entrevista.dart`), tras cada victoria que cuenta (no en el
  amateur ni en las exhibiciones del reality), en la pantalla del resultado: dar las gracias (+1 de
  tirón y moral; se la dedicas a tus hijos o a tu pareja), pedir a un rival (el que está hasta cuatro
  puestos por encima, o el campeón si eres top 3; +3 de tirón; la siguiente oferta es contra él el 60%
  de las veces y él te contesta por mensaje) o calentar al público (+4 de tirón y 3% más de
  seguidores, pero el siguiente rival llega 1,5% mejor). En los dos modos.

### Límites, para no engañarse

- Probado con tests y capturas a 360 dp con las dos fuentes, incluida la noche entera hasta la
  entrevista; no se ha jugado en el emulador.


## Campamento fuera, los expertos, los momentos clave y la esquina del establo (20 de noviembre de 2026)

"Continúa profundizando y mejorando cosas así, y añade más." (`test/tanda10_test.dart`, capturas
`tanda10_*`.)

- **El campamento fuera** (`lib/campamento.dart`). Con la pelea firmada y cuatro semanas o más, una
  vez por pelea: Tailandia (golpeo, 4.000), Daguestán (lucha, 3.500), Brasil (sumisiones, 4.500) o
  altura (cardio, 3.000). Lo de allí se entrena un 40% mejor durante el campamento (la altura
  multiplica por 1,6 la mejora del cardio); el viaje da +8 de fatiga y, con pareja, +15 de tensión en
  casa (y un mensaje). Se acaba con la pelea. Línea en el campamento de Inicio y hoja con los
  destinos.
- **El pronóstico de los expertos** (`lib/pronostico.dart`): siete firmas de los medios inventados
  eligen ganador con la probabilidad de las cuotas y su sesgo (siempre el mismo, de −0,12 a +0,12); la
  misma pelea da los mismos pronósticos, en la oferta y después de firmar. En la oferta y en el
  campamento ("4 de 7 van contigo"), con la hoja de quién va con quién. Tras la pelea, el titular; ganar
  con un tercio o menos a favor ("callas a los expertos") da +2 de tirón y aviso.
- **Los momentos clave** (`lib/momentos.dart`), en el resultado: caídas, sumisiones, el asalto ganado
  por 12 golpes o más, tres derribos o más, y siempre cómo acabó (también un KO antes del primer
  descanso). Como mucho cinco.
- **La esquina del establo** (modo entrenador): en las peleas del top 10 del mundo, la gente de tu
  establo suma 6 + 2 por nivel de entrenador a su puntuación (sobre unos 250 puntos), y te escribe
  después de cada pelea.

### Límites, para no engañarse

- Probado con tests y capturas a 360 dp con las dos fuentes; no se ha jugado en el emulador.
- La esquina del establo solo empuja en las peleas del top 10 que corre el Manager, no en la
  simulación anual del mundo.


## Los entrenadores rivales, la noche después y la pared del gimnasio (20 de noviembre de 2026)

"Continúa profundizando y mejorando cosas así, y añade más." (`test/tanda11_test.dart`, capturas
`tanda11_*`.)

- **Los entrenadores rivales** (`lib/entrenadores_rivales.dart`). Cada peleador del mundo tiene su
  esquina, siempre la misma: en las ligas de prestigio 80 o más, uno de diez entrenadores de élite
  (pocos y repetidos, como en la realidad: llevan a muchos); en las demás, un entrenador regional con
  su gimnasio. Nombres inventados. Se ve en el informe del rival ("Su esquina: …") y en la pelea, donde
  el rincón rival habla con su nombre. Entrenando, cada pelea de tu pupilo es un duelo contra ese
  entrenador: se lleva la cuenta (app Equipo, panel Duelos; los de élite en dorado), los duelos con la
  élite son noticia, y la primera victoria contra uno de élite entra en tu historia.
- **La noche después**: tras cada pelea profesional, una decisión. Ganando: celebrarlo (+6 de moral,
  +5 de fatiga, 2% más de seguidores; a un rebelde o un showman, 10% de que haya fotos y la promotora
  pierda 5 de satisfacción) o a casa a descansar (−15 de fatiga, +2 de moral). Perdiendo: al gimnasio a
  ver el vídeo (+1 de disciplina, −2 de moral, una sesión de los deberes hecha) o desconectar unos días
  (+5 de moral, −20 de fatiga). Entrenando, se cuenta desde el pupilo.
- **La pared del gimnasio** (pestaña Gimnasio): tus cinturones por promotora (con cuántos combates por
  el título ganaste), los campeones que salieron de tu esquina y los campeones que entrenan contigo.

### Límites, para no engañarse

- Probado con tests y capturas a 360 dp con las dos fuentes; no se ha jugado en el emulador.
- El entrenador de cada peleador sale de su nombre y de su liga: si cambia de liga grande a regional,
  cambia de esquina.


## Retirar a una leyenda, peleador del mes, galas benéficas y seminarios (21 de noviembre de 2026)

"Continúa." (`test/tanda12_test.dart`, capturas `tanda12_*`.)

- **Retiras a una leyenda.** Un veterano que pierde contigo (35 años o más y, antes de los 37, con ocho
  derrotas o más; nunca un campeón) puede anunciar la retirada en la misma jaula: 50% si fue por KO,
  35% si no. Sale del mundo, entra en las leyendas retiradas y es noticia; si tenía nombre (15
  victorias o un cinturón), entra en tu historia. Logro: Fin de una Era.
- **Peleador del mes**: una victoria con nota de 8,5 o más, una vez al mes, la premia un medio
  (+2 de tirón, +1 de reputación, mensaje del medio y aviso; entrenando, +2 de confianza del pupilo).
- **Galas benéficas**: 0,4% por avance (con la pausa entre decisiones y nunca a seis semanas o menos de
  una pelea). Participar: +5 de moral, 4% más de seguidores, +3 de tirón y +6 de fatiga; entra en tu
  historia.
- **Seminarios** (modo entrenador, app Equipo): uno al mes; cobras 1.500 más 500 por nivel y 1.000 por
  campeón, cada tres dan un punto de experiencia, y si entrenas a alguien su confianza baja 1 (ese fin
  de semana entrena solo).

### Límites, para no engañarse

- Probado con tests y capturas a 360 dp con las dos fuentes; no se ha jugado en el emulador.
- La batería completa de la tanda 11 se paró a medias (el equipo estuvo suspendido y no había dado
  ningún fallo hasta entonces) y se pasó entera junto con esta.

## Preparado para publicar: guías, paquete, privacidad y el juego en tres idiomas (21 de noviembre de 2026)

"Actualiza los tutoriales, añade uno cuando sea modo entrenador, haz todas las cosas para preparar su
salida, paquete, privacidad, menos hacer el apk." Respuestas: traducir todo ahora, `com.bestar.mma`,
contacto Altanovagames@gmail.com.

- **Guía**: puesta al día con lo nuevo (la noche de la pelea, la temporada, fuera de la jaula) y seis
  secciones propias del entrenador, que van delante y se abren solas la primera vez que entras
  entrenando (`guiaEntrenadorVista`, guardado).
- **Publicación**: id `com.bestar.mma`; el AAB no se firma con la clave de depuración (falla sin
  `android/key.properties`); política de privacidad en tres idiomas y su página
  (`docs/privacidad/index.html`); ficha de la tienda en tres idiomas; gráficos de 1024 x 500; el
  paquete de los nombres reales al día y explicado (`paquetes/LEEME.md`); checklist rehecha.
- **Traducción, medida**: 4.378 plantillas de texto en el código (1.530 en `manager.dart`, 365 en
  `home_screen.dart`), todas con inglés y portugués; 4.544 entradas por idioma en el diccionario
  generado (con las variantes sin emojis de las breves de prensa y los rótulos cortos). Se traduce al
  pintar (`Tx` en lugar de `Text`, 827 sitios), así que la lógica que compara frases y las partidas
  guardadas no cambian. `test/traduccion_test.dart` repite la extracción en Dart y falla si falta algo.
- **Idioma**: la primera vez sale del móvil (es, pt, en; catalán, gallego y euskera → español; el resto
  → inglés); cambiarlo en Ajustes repinta la app al momento (`IdiomaScope`).
- **Desbordes**: `test/pantallas_360_test.dart` recorre ahora sus 14 pantallas (menú, creación, las
  cuatro pestañas, el móvil con sus 14 apps, la pelea, la mesa, la retirada...) en los tres idiomas, sin
  desbordes. Las capturas en inglés y portugués sacaron fugas que se arreglaron: el peso pegado al
  apodo, la lectura de la esquina ("R1 Apretado"), el botón de derribo, "/mes", las fechas cortas y los
  titulares sin emoji.

### Límites, para no engañarse

- La traducción es automática por plantillas: lo que el código pega a mano sin separador y no pasa por
  `traducir()` puede salir en español. Las 14 pantallas se han mirado en capturas; el resto de diálogos
  y avisos solo está cubierto por el test de cobertura, no a ojo.
- Las traducciones las he escrito yo, sin revisión de un nativo. El portugués es de Brasil.
- Suite completa: 863 en verde y 4 rojos en `pantallas_realismo_test.dart`, que eran la guía del
  entrenador abriéndose sola encima de la pantalla; arreglado (y con test propio), ese archivo pasa
  entero. La suite no se ha vuelto a pasar entera después.
- No se ha jugado en el emulador en inglés ni en portugués.

## Más frases de pelea, eventos y momentos, en los tres idiomas (22 de noviembre de 2026)

"Incluye más frases para eventos y eventos de pelea en los 3 idiomas directamente."

- **Narración de la pelea** (`lib/narrativa.dart`): 78 frases nuevas, escritas en español, inglés y
  portugués (234 líneas), sobre todo en las listas que tenían menos variedad: golpe al cuerpo (de 4 a 12),
  golpe a la cabeza (de 8 a 16), espalda, guardia, montada, abucheos y avisos del árbitro. Las de KO
  llevan "KO!", que es como el motor cierra la pelea; las demás no llevan ninguna de las palabras que la
  cierran (comprobado al insertarlas).
- **Diez eventos con decisión nuevos** (`random_events.dart`, textos y notas en `eventos_texto.dart`):
  un profesional de visita para hacer guantes, un día con la cámara de la tele local, firma de
  autógrafos, el reto viral, mudarse al lado del gimnasio, una nutricionista nueva, clase para los
  chavales, te nombran en redes, comentar una velada y un antiguo compañero de tu rival que vende sus
  manías.
- **Dieciocho momentos** nuevos (los que pasan solos), traducidos en `tool/traduccion/momentos.txt`.
- El aviso del árbitro en el clinch llevaba " Los separan." en español pegado a la frase traducida:
  ahora se traduce.

### Límites, para no engañarse

- Probado con los tests de eventos, narración, traducción y pelea; no se ha jugado en el emulador.

## Diez capas de profundidad para los dos modos y opciones avanzadas de partida (22 de noviembre de 2026)

"Hazlas todas pacientemente y de una en una, que queden lo más completas posibles, la 6 hazla que cuando
crees una partida salga elegir opcional en opciones avanzadas, y mete más opciones avanzadas de
personalización de la partida." Todo sirve para el peleador y para el entrenador, con texto en los tres
idiomas.

1. **Golpe de firma** (`lib/firma.dart`). Catorce armas (cruzado, gancho, uppercut, patada alta, rodilla,
   codo, hígado, patada baja, ground and pound y cinco sumisiones). El motor apunta con qué acaba cada
   pelea; a la tercera con la misma, es tu firma (o la que se deduce del récord, en los del mundo). Con
   firma de pie la buscas el 45% de las veces y tumba un 10% más; con firma de suelo, +6 a la sumisión
   cuando la posición lo permite. La frase del KO sale del arma. El informe del rival dice "Su arma".
2. **Te estudian** (`lib/estudio.dart`). Si casi siempre ganas igual (KO, sumisión o decisión), los
   rivales lo preparan: hasta un 4% peor de forma si tu plan es el que esperan, y un 1,2% mejor si les
   sorprendes. Sale en la ficha y en el plan de pelea ("Lo esperan" / "Sorpresa").
3. **Rodaje en grandes noches** (`lib/escenario.dart`). Normal, grande (estelar, título, fuera de casa
   con mucho público) o enorme. Sin rodaje, los nervios gastan aire y precisión en los asaltos 1 y 2.
   Medido entre iguales: gana el 50% sin nervios, el 45% con nervios a medias y el 40% bloqueado. Las
   noches grandes que pasas, el carisma y un psicólogo los bajan.
4. **Patrocinios con cláusulas** (`lib/clausulas.dart`). Primas por victoria o por acabar, rebaja por
   derrota, exclusividad, publicaciones y actos obligatorios, cláusula moral (un escándalo la rompe),
   rendimiento y, entrenando, prima del establo. Se ven en la oferta y en el hueco de la marca.
5. **Torneos de grappling** (`lib/grappling.dart`). Open de Jiu-Jitsu (nivel 58), Nacional de Grappling
   (67) y Copa Mundial (78, por invitación). Llegan como evento; cada combate se resuelve por nivel de
   suelo y cansancio, y deja medalla, seguidores y fatiga.
6. **Mercado de promotoras vivo** (`lib/mercado.dart`), **opcional**: en la creación de partida, en
   "Opciones avanzadas". Cada mes, con un 3,5%, una promotora quiebra (y vuelve años después), compra a
   otra, se fusiona o asalta la plantilla de otra. La IMAF, la AFL, la DWC y la UFA no se pueden comprar.
   Las ligas que no están activas desaparecen de ofertas, rankings y simulación. Se ve en Ranking.
   **Más opciones avanzadas** (`lib/opciones_partida.dart`): lesiones, eventos y economía en tres grados
   (x0,6 / x1 / x1,5 lesiones; x0,6 / x1 / x1,6 eventos; x0,8 / x1 / x1,25 bolsas), tentaciones (dopaje
   y escándalos) sí o no, y carrera larga (tres años más antes de que el cuerpo diga basta).
7. **Mudarse de base** (`lib/base.dart`). Las Vegas, Phuket, Majachkala, Río, Dubái, Madrid y Londres:
   impuestos (como diferencia con los de tu país, para no tocar la economía de quien no se mueve),
   coste de vida, especialidad que se entrena mejor y, a los doce meses, el público de allí te siente
   local. Mudarse cuesta 3.000 (15.000 entrenando) más el coste de vida. Desde Gimnasio.
8. **Equipo técnico con carácter** (`lib/equipo_tecnico.dart`). Leal, ambicioso, conflictivo o
   tranquilo (sale del nombre: siempre el mismo). La lealtad sube con las victorias y baja con las
   derrotas y los impagos; piden subidas, chocan entre ellos y otros gimnasios intentan llevárselos. Por
   debajo de 30 se van; el que se va mal puede llevarse a alguien. Un equipo unido entrena un 4% mejor;
   uno con desgana, un 6% peor. App Esquina.
9. **Némesis con memoria** (`lib/nemesis.dart`). Calor de 0 a 100 por rival: +15 por pelea (si ya había
   historia, o si acabó antes o hubo polémica), +10 si acaba antes, +12 si hay polémica, +10 por el
   título, +8 por la rueda de prensa o el cara a cara, +10 por plantarle cara en un encontronazo. Se
   enfría 2 al mes si nada lo aviva. Desde 50 es tu némesis. El calor vende (hasta +30% de bolsa) y la
   pelea es más guerra: los dos salen más motivados, gastan más y hay más finales (comprobado en 500
   peleas). Entrenando, la rivalidad es también entre gimnasios. Ficha (Rivalidades) e Inicio.
10. **La vida después de la jaula** (`lib/despues.dart`, `lib/despues_screen.dart`). Al retirarte, o al
    colgar la pizarra, además de entrenar:
    - **Comentarista**: te ficha la cadena de más prestigio a tu alcance según tu fama. Cada mes narras
      la estelar de su liga, que se pelea de verdad con el motor entre peleadores del mundo y queda en
      su récord. Te mojas con quién gana y cómo; acertar con el tapado da más credibilidad, fallar con el
      gran favorito quita más, y mojarte en directo lo duplica. Contratos de doce eventos: te suben de
      cadena, te renuevan o te echan (y quizá te quiera una menor). Tras una decisión polémica te
      preguntan en directo: hablar claro da fama y enfada a la promotora.
    - **Promotor**: 40.000 de licencia, jaula y seguro. Fichas a peleadores de las ligas pequeñas (los
      buenos no firman con una promotora sin nombre), eliges recinto (pabellón, polideportivo, arena) y
      promoción, y cada evento se cuadra: entradas, tele (desde 25 de prestigio) y patrocinio contra
      bolsas, alquiler, producción, promoción y seguro médico. Cinturones propios por peso. Los que
      encadenan victorias se van a las grandes. Con más de 20.000 en rojo, cierras.
    - Medido: seis promotoras de dos años llevadas con cabeza acaban entre -100.000 y +150.000 de
      balance (con los 40.000 de arranque), con 17 a 29 de prestigio; ninguna quiebra. Seis comentaristas
      que van siempre con el favorito: cuatro siguen y dos no renuevan al primer contrato.

### Límites, para no engañarse

- Probado con tests propios (`firma`, `estudio`, `escenario`, `clausulas`, `grappling`, `mercado`,
  `base`, `equipo_tecnico`, `nemesis`, `despues`, `despues_economia`) y capturas a 360 dp en los tres
  idiomas de las opciones avanzadas, los caminos de la retirada, la mesa de comentaristas, la promotora
  y las rivalidades. No se ha jugado en el emulador.
- La segunda vida no tiene cofres, ni contrataciones de otras cadenas a mitad de contrato, ni
  negociación de bolsas: se paga lo que pide cada peleador.
- Las traducciones son mías, sin revisión de un nativo.
- **Arreglos que sacó la batería completa**: con el mercado vivo, (1) los combates semanales pedían el
  ranking de una promotora recién cerrada, lo encontraban vacío y lo rellenaban con diez inventados, sin
  comparar los nombres del lote entre sí: en 5 de 8 carreras simuladas de 25 años acababa habiendo dos
  peleadores con el mismo nombre (0 de 8 tras el arreglo: una cerrada no tiene ranking ni relleno, y los
  inventados se comparan uno a uno); (2) el mundo encogía con cada fusión, porque las plazas de la
  absorbida desaparecían: ahora pasan a la que absorbe, y las de una que quiebra, a la abierta más
  parecida de su peso; (3) aplicar el mercado topaba el prestigio en 98 y dejaba a la UFA en 98 en todas
  las partidas, con o sin mercado (cambiaba el puesto de entrada de quien viene de la UFC): ya no.
- **Batería completa** tras los arreglos: 960 en verde y 1 rojo, el de "no gana el cinturón por detrás",
  que se caía cuando el mercado cerraba o fusionaba la promotora del test a mitad de prueba (buscaba un
  cinturón que ya no existía; el juego no lo fuerza en ningún sitio). Arreglado en el test y en verde
  suelto. En otra pasada salió el rojo conocido por azar de la fatiga del campamento (`peso_test`), que
  pasa suelto.

## Peleas de NPC justas, campeones que se quedan, el Climent Club y la segunda vida a la vez (22 de noviembre de 2026)

"Los peleadores NPC pelean demasiado, no es normal que en 2028 Mor Dieng esté 9-5, además ha peleado y
perdido tres veces seguidas por el título... Añade a Pepe Torres en WOW, todos los del Climent donde
estén, Enrique Marín muévelo a WOW... los campeones se van muchas veces y queda vacante el título...
cada vez que gano una pelea me suman una pelea restante de contrato... que puedas ser a la vez
comentarista, entrenador y tener tu promotora..."

- **El contrato que crecía** no era un fallo de cuentas: era la cláusula de campeón (con el cinturón, el
  contrato se alarga una pelea), que venía de serie en toda promotora no regional (Cage Warlords
  incluida) y no se explicaba. Ahora solo viene de serie desde 80 de prestigio (UFC, PFL, ONE); alarga
  como mucho dos veces y luego toca negociar; cada vez sube la bolsa un 10% y lo avisa tu agente. En la
  Agenda se ve que la llevas.
  Y no se ejerce sola: "entonces solo puedo salir de la liga si pierdo, eso no debe ser así". Cuando la
  promotora la quiere ejercer sale una tarjeta en Inicio: seguir y defender (una pelea más, +10%) o dejar
  el cinturón vacante e irte (lo hereda el aspirante y el contrato acaba como cualquier otro: te ofrecen
  renovar y puedes decir que no). `test/clausula_campeon_test.dart`.
- **Peleas de NPC.** Medido en tu peso, dos años: el top 5 de cada liga hace unas 4 peleas (2 al año;
  campeones y top 5 de cualquier liga, como mucho 2 al año y 5 meses entre peleas; 6 tras perder por el
  título). Emparejamientos a tres puestos o con los del 11 al 15, no el #1 con cualquiera. El ranking es
  una escalera: ganar a uno de arriba te pone en su puesto y corre a los de en medio; tres victorias
  seguidas suben; dos derrotas seguidas caen. El aspirante al título viene de ganar y no perdió por el
  cinturón en el último año; el resultado depende del nivel (antes, 60% fijo para el campeón), y el
  aspirante derrotado baja al #3. De lo que había al empezar en el top 5, a los dos años sigue un 30%.
  `test/peleas_npc_justas_test.dart`.
- **Campeones al cerrar el año.** Antes el 35% se iba fichado cada año. Ahora cada campeón decide una
  vez si escucha ofertas (`probabilidadDeSaltoDeCampeon`: 40% con 25 años o menos, 6% con más de 31,
  más si tiene techo o va invicto) y se retira la mitad que antes; las ligas de arriba valoran a las
  promesas jóvenes del top 5 por su techo. Medido: el 78% sigue con su cinturón, el 11% da el salto,
  el 5% se retira. `test/campeones_del_ano_test.dart`.
- **Climent Club** (next-fight.com, 25 fichas; Sherdog devuelve 403 y no se rodea). Ya estaban casi
  todos donde pelean. Entran Pepe Torres (José Torres, Jávea, 11-1, 2 KO y 4 sumisiones según
  combatreg) en el pluma de WOW, de #4 (los de detrás bajan un puesto), y a la AFL Ahmed El Idrissi,
  Raúl Guzmán y los amateurs (Kachidze, Albentosa, Pérez Negoita, los Molina Cortés, Rubén Gálvez).
  No entra Alfredo Cruz Sarrión (sin pelear desde 2015) ni Stella Abalos (no hay división femenina).
  El "Jose Torres" que ya había en WOW (34 años, 14-6-1) es otra persona. Enrique Marín pasa de BCF a
  WOW. Nombres retocados y reales en el paquete, como siempre.
- **Novedades de la base en partidas empezadas** (`lib/novedades_base.dart`): el mundo de una partida
  no vuelve a leer la base; las altas y mudanzas de cada novedad se aplican una vez al cargar.
- **La segunda vida, a la vez.** La mesa, la promotora y una agencia de representación nueva son
  independientes: se pueden llevar juntas y junto al gimnasio (desde Inicio, "Fuera del gimnasio"; el
  mes del gimnasio las mueve). Sin gimnasio, el mes se pasa a mano.
  - La promotora tiene caja propia: capital inicial de 20.000 (más 40.000 de licencia, jaula y
    seguro), oficina 1.000 al mes, equipo (matchmaker 2.500, equipo completo 7.000) y tu sueldo
    (0/2.000/5.000/10.000). Pones o sacas dinero. Cuentas por concepto y resultado del año. Quiebra si
    cierra el mes con más de 20.000 en rojo.
  - El cartel lo montas tú (pelea a pelea, del mismo peso, con las reglas del cinturón) o usas la
    propuesta; con equipo, este puede organizar solo el evento de cada mes (el completo elige recinto y
    promoción). Un evento al mes. Bar y merchandising: 5 por espectador. Tu establo, tus representados
    y las promesas que ojeaste pueden pelear para ti si no tienen contrato con una grande.
  - Mánager: comisión del 10, 15 o 20% de cada bolsa (más alta, firman menos); hasta 4-10
    representados según tu fama; viajes de ojeo a seis destinos (uno cada tres meses) que traen
    promesas de allí con su techo estimado; buscarles una promotora mejor (una vez cada tres meses); si
    pasan ocho meses sin pelear, se van.
  - Medido: seis promotoras de dos años llevadas con cabeza y sin equipo acaban entre -4.000 y +83.000
    de balance (antes del bar, todas perdían 30.000-55.000).

### Límites, para no engañarse

- Tu pupilo principal (el que llevas en el gimnasio) no pelea en tus carteles: tiene su carrera con sus
  contratos. Sí tu establo.
- Probado con tests y capturas a 360 dp en los tres idiomas; no se ha jugado en el emulador.
- Las fuentes del Climent son de una web de terceros (next-fight) y combatreg: sin Sherdog no se ha
  podido cotejar con una segunda fuente.

## Cuatro modos de juego, la promotora y la agencia a fondo (25 de noviembre de 2026)

"Que las promotoras puedan firmar patrocinadores, negocien renovaciones con peleadores o lo delegues a tu
equipo... que puedas incluso superar a la UFC. Además añádelo como modo de juego... que no haya que
desbloquearlos... que puedas hacer eventos en diferentes ciudades y países... una especie de contender...
más de 20 cosas a cada modo."

**Modos.** En Nueva partida: crear peleador, elegir uno que existe, entrenador (ya sin candado), llevar
una promotora y ser mánager. Los dos nuevos empiezan sin carrera previa: nombre, edad, nacionalidad y de
dónde vienes (empresario: más dinero y sin nombre; ex peleador: nombre y dinero justo; periodista:
nombre y poco dinero), dificultad (150.000 / 250.000 / 400.000, por el origen) y opciones avanzadas. Al
retirarte sigues pudiendo llevar todo a la vez.

**La promotora** (`lib/promotora_pro.dart`; caja, cuentas y equipo ya estaban):
1. 17 ciudades en 13 países, cada una con coste, precio de la entrada, afición, comisión atlética y
   prestigio mínimo. 2. Fuera de casa, viajes y hoteles de quien no es de allí. 3. Licencia la primera
   vez en cada país. 4. Abu Dabi y Riad pagan un canon por acogerte si tienes nombre. 5. Los de allí
   venden más (hasta un 40%). 6. Aficionados por país, que crecen con cada evento y llenan el siguiente.
   7. Cinco recintos, del pabellón (900) al estadio (40.000, prestigio 85). 8. Contratos de varias
   peleas con bolsa y victoria. 9. Interés en firmar: prestigio frente a su nivel, tu fama, el dinero
   ofrecido y pelear en casa; pagando más se ficha mejor. 10. Renovaciones: piden más si ganan o tienen
   el cinturón; aceptar, ofrecer menos (puede salir o enfadarle hasta irse) o dejarle ir. 11. El abogado
   las lleva por ti. 12. Ánimo: sin pelear se enfrían y piden la carta. 13. Las grandes vienen a por tus
   estrellas y pagan la rescisión (o te niegas y se enfada). 14. Lesiones: KO, unos meses fuera; bajas de
   última hora que tu matchmaker sustituye (si no, se cae la pelea). 15. La tele (regional, nacional,
   streaming, gran cadena) por prestigio: paga por evento y exige eventos al año, o rompe. 16. PPV con
   plataforma o gran cadena: compras según tus estrellas, tu nombre y tus aficionados. 17. Patrocinadores
   por sector (apuestas pagan más), con eventos mínimos al año. 18. Personal: marketing, abogado, médico
   y ojeador. 19. El banco presta según el prestigio, al 1,2% mensual. 20. Tienda y merchandising cada
   mes. 21. Bono de la noche. 22. Series de aspirantes: veladas baratas de promesas sin contrato; los que
   ganan quieren firmar. 23. Campeón que no defiende en nueve meses, vacante. 24. Peleador del año.
   25. Ranking de promotoras del mundo con la tuya dentro; el prestigio llega a 100 y puedes superar a la
   UFA (es noticia e hito). 26. Equipo completo que elige recinto y ciudad (las que pagan canon).
   - Medido, diez años con ambición (equipo completo desde el principio, fichar cada mes, tele, marcas,
     PPV): dos de tres llegan a 99 de prestigio y superan a la UFA, con ~100 millones en caja; la otra
     quiebra en el primer año y medio por gastar demasiado pronto.

**La agencia** (`lib/agencia_pro.dart`):
1. Ofertas de pelea de su promotora (llegan solas o las buscas, una al mes). 2. Pedir más bolsa: sube o
   la retiran. 3. Las pactadas se disputan con el motor en su mes y cobras tu parte. 4. Campaña por el
   título para un #1-#3. 5. Patrocinios para tus clientes, con tu 20% cada mes. 6. Campamentos de élite
   (mejoran sin pasar de su techo; si ya están en él, no se cobra). 7. Rondas de medios: seguidores.
   8. Buscarles una promotora mayor. 9. Contratos de dos años: renuevan si están contentos; las estrellas
   piden menos comisión. 10. Satisfacción: sin pelear se enfrían. 11. Otras agencias se llevan al
   descontento. 12. Prima de fichaje para convencer. 13. Comisión del 10, 15 o 20%. 14. Personal:
   asistentes (+3 clientes cada uno), abogado y jefe de prensa. 15. Ojeadores fijos por destino: una
   promesa al mes. 16. Viajes de ojeo. 17. Nombre de la agencia (de boutique a superagencia), que sube
   con victorias y cinturones de los tuyos. 18. Valor de mercado de cada cliente. 19. Mánager del año.
   20. Cuentas de la agencia por concepto. 21. Hoja de acciones por cliente.

`test/promotora_pro_test.dart` (14), `test/agencia_pro_test.dart` (8), `test/promotora_larga_test.dart`,
capturas a 360 dp en los tres idiomas (pendientes, cartel, cuentas, equipo, personal, ranking, fichajes,
agencia, acciones del cliente, creación de los dos modos y su arranque, la ayuda).

### Límites, para no engañarse

- No se ha jugado en el emulador.
- Las ciudades, cadenas y marcas son inventadas o genéricas; los números (cánones, precios) son
  estimaciones razonables, no datos de promotoras reales.
- Las peleas que pacta el mánager las disputa el motor como cualquier pelea del mundo; no hay pantalla
  de combate para ellas.

## Nueve arreglos de realismo (25 de noviembre de 2026)

Una tanda de avisos del jugador, uno a uno:

1. **El campeón ya no pide el cinturón.** Tras una defensa, la rueda de prensa pregunta "¿quién es el
   siguiente?" (`SituacionPrensa.defensa`) y la entrevista apunta al #1 (`Manager.rivalParaPedir`).
2. **Los detalles del campamento, plegados.** Llegada, campamento fuera, expertos, plan, rivalidad y
   tamaño de la noche van en un desplegable; plegado enseña cómo llegarías hoy.
3. **Entrar en una liga según lo que traes** (`lib/merito.dart`). Cinturones de otras promotoras (el mejor
   cuenta, y uno más si hay dos), invicto largo, nivel frente a su ranking y, en los jóvenes, el techo.
   No da puesto (en la UFA se entra sin ranking) sino *crédito*: victorias que la promotora da por hechas
   en la escalera de rivales de quien no tiene ranking. Cada derrota allí quita dos. Medido: el 21-0
   campeón de WOW y Cage Warlords debuta en la UFA contra un clasificado (entre el 7 y el 15), el
   campeón de la PFC entra mejor que nadie, el novato normal sigue empezando contra gente sin ranking,
   y en la WOW un gran talento se cruza desde el principio con un 7-12. Con cartel, ganar al primer
   clasificado ya te mete en el top 15.
4. **Noches con número y Fight Night** (`lib/cartelera.dart`). En las grandes (prestigio 90 o más) una de
   cada tres noches lleva número (unas trece al año, `esNocheNumerada`); las demás son "UFA Fight Night".
   Las peleas por el cinturón y las superpeleas van siempre en una numerada. En una numerada el coestelar
   es del top 10 (o de un top 15 con tirón 85) y quien no tiene ranking va, como mucho, al cartel
   principal.
5. **Llegar antes al viaje, con tiempo.** La opción de llegar diez días antes sale entre veinte y diez días
   antes de la pelea, no a dos; irse de campamento fuera, con diez días o más.
6. **El boxeo, de verdad.** Desde la UFA la llamada viene de su propia marca, **UFA Boxing** (como la
   empresa de la UFC, que tiene su liga de boxeo: con contrato no se boxea con cualquiera); desde las
   demás grandes, de una promotora de boxeo con permiso de la tuya. La cabecera dice "UFA Boxing 6 ·
   Boxeo, a 12 asaltos", nunca una noche de MMA. Y se juega en la pantalla de combate con el mismo motor
   en modo boxeo (`FightEngine.boxeo`): doce asaltos de tres minutos, solo puños (sin derribos ni suelo;
   el clinch lo separa el árbitro), guantes que pegan la mitad, cuenta tras cada caída (quien se levanta
   sigue; la tercera del asalto es TKO), 10-8 por caída en las tarjetas, frases sin patadas ni reja y sin
   el botón de derribo. El golpeo de MMA vale menos: hasta la pelea baja a su nivel de boxeo menos cinco.
   Medido con una estrella 85 contra los seis boxeadores: gana en torno al 20-25%, y algo más de la mitad
   acaba antes del límite.
7. **La pareja, siempre novia.** Los nombres de chico salen de la lista; en las partidas guardadas con uno,
   la pareja pasa a una novia al cargar.
8. **Elegir rival, de vez en cuando** (`Manager.probabilidadDeElegirRival`). Antes, todo clasificado
   elegía entre tres en cada oferta. Ahora: 4% de base, más con el top 5, una racha de tres o tirón 60
   (22% como mucho), y no dos veces en el mismo año.
9. **Sin ofertas del mundial amateur siendo profesional.** El IMAF (prestigio 0, sin reputación mínima)
   entraba en la lista de promotoras que llaman a un profesional sin contrato.

Pruebas: `test/merito_test.dart`, `test/boxeo_test.dart` (motor en modo boxeo, UFA Boxing),
`test/tanda8_test.dart` (noches numeradas), `test/realismo_test.dart` (el viaje),
`test/tanda9_test.dart` (la pareja), `test/torneos_test.dart` (elegir rival),
`test/sin_amateur_de_pro_test.dart`, y capturas a 360 dp de la noche de boxeo
(`test/pantallas_realismo_test.dart`). No se ha jugado en el emulador.

## Los otros modos, desde tu perspectiva (26 de noviembre de 2026)

Aviso del jugador: "el modo entrenador parece que tú eres el peleador; que no sea así: puedes coger
varios peleadores, aunque muchos no, y lo ves desde tu perspectiva, la del entrenador. Los otros modos
igual, con diferentes páginas; y si eres varias cosas a la vez, un selector simple y eficaz para pasar
de un rol a otro".

**Entrenador**
- La barra de arriba dice ENTRENADOR. La segunda pestaña ya no es PELEADOR sino **ESTABLO**
  (`lib/home/tab_establo.dart`):
  - arriba tú: rango, nivel y lo que falta, récord dirigido y del establo, campeones y premios;
  - luego todos tus peleadores, el pupilo principal primero, con su próxima pelea;
  - después fichar, métodos, seminarios, ojeo, duelos y legado. En el móvil ya no se repite
    (la app Equipo solo sale sin pupilo).
  - El pupilo principal abre su ficha completa; los demás, una hoja con atributos, techo
    estimado, su pelea, sus últimas peleas y "Dejar ir".
- **Calendario del establo** (`lib/establo.dart`, sección del mismo nombre en `Manager`):
  - Cada uno de tu establo tiene peleas con fecha. Su promotora le busca rival de su peso y su altura
    (±3 puestos; sin ranking, de su nivel) con cinco a nueve semanas de campamento, al ritmo de
    `puedePelear`.
  - El campeón defiende contra un aspirante que viene de ganar; un #1-#3 que viene de ganar puede ir
    al cinturón.
  - El día de la pelea, en Inicio: **ir a su esquina** (se juega en la pantalla de combate y tú das
    las órdenes) o **que vaya tu ayudante** (se disputa sola). Si no decides, va el ayudante.
  - Si tu pupilo principal pelea ese día, va el ayudante.
  - Cobras el 10% de la bolsa (el doble si gana); el resultado va al récord, al ranking y al
    cinturón, y a tu carrera.
  - Las peleas de NPC no tocan a quien tiene fecha: nadie pelea dos veces.
- Inicio dice "TU PUPILO PRINCIPAL" y los avisos hablan de él, no de ti. Tiene una tarjeta con la
  agenda del establo.

**Promotora y agencia** (`lib/despues_screen.dart`): cada una con sus páginas abajo, como el modo
peleador, y una línea arriba que dice para qué es cada página.
- Promotora: Hoy (pendientes, cómo va, próximo evento), Eventos (cartel, recinto, series), Plantilla
  (contratos y fichajes) y Empresa (cuentas, equipo, personal, ranking).
- Agencia: Hoy (ofertas y cómo va), Clientes, Fichajes (ojeados, a quién representar, viajes) y
  Oficina (comisión, personal, cuentas).
- La mesa, una página. "Pasar el mes" está en la página de hoy de cada oficio, sin tener que volver
  al resumen.
- Con un solo negocio se abre en él; al empezar uno, vas a él; al cerrarlo, vuelves al resumen.

**Selector de rol** (`lib/widgets/selector_de_rol.dart`): la etiqueta de la izquierda de la barra
superior dice tu rol; con más de uno, al tocarla salen tus oficios con cómo va cada uno (Gimnasio,
Resumen, La mesa, Promotora, Agencia) y un toque te lleva. Desde el gimnasio abre la promotora o la
agencia; desde ahí, "Gimnasio" te devuelve.

Pruebas: `test/establo_test.dart`; capturas a 360 dp en `test/pantallas_realismo_test.dart` (el
establo: día de pelea, agenda, pestaña, ficha, selector, la promotora desde el gimnasio y la esquina) y
`test/pantallas_360_test.dart` (páginas de la promotora y la agencia, selector, en los tres idiomas).
No se ha jugado en el emulador.

## El gimnasio del entrenador, semana a semana (26 de noviembre de 2026)

Aviso del jugador: "que en el modo entrenador salgan todos los peleadores por igual aunque tengas un
principal, y les pongas fácilmente a cada uno qué entrenar esa semana; en la pantalla principal, en vez
de salir como si fueses un peleador, una pantalla de entrenador con estadísticas y peleadores".

- **Inicio del entrenador** (`lib/home/inicio_entrenador.dart`): arriba tú (rango, nivel, récord
  dirigido y del establo, campeones, días a la próxima pelea de cualquiera de los tuyos y tu progreso).
  Debajo, **Esta semana**: todos tus peleadores por igual, el principal incluido, con su forma (fresco,
  en forma, cansado, sobrecargado, lesionado), su ánimo, su próxima pelea y cinco botones de enfoque
  (golpeo, lucha, sumisiones, defensa, descanso). Un toque cambia lo que entrena. Luego la sesión del
  principal, la agenda y el **parte del gimnasio** (mejoras, lesiones, altas, quien se va).
- **El enfoque** (`lib/establo.dart`, `Manager.ponerEnfoque`): al principal le elige las dos
  sub-habilidades más flojas de esa disciplina (también para el campamento); en descanso, su sesión
  descansa. Los del establo entrenan solos cada avance: suben un punto de lo que trabajan con una
  probabilidad que sale de lo que tú sabes enseñar de eso (`CarreraDeEntrenador.bonusPara`), más en su
  campamento (las seis semanas antes de su pelea), menos cansados, y nunca por encima de su techo.
  Medido: un año trabajando sumisiones, unos cinco puntos ahí y menos en lo demás.
- **Fatiga, lesiones y ánimo**: entrenar cansa y descansar recupera. Pasados 70 de fatiga, se pueden
  lesionar entrenando (una baja de dos a cinco semanas). Una lesión que llega a su fecha tumba la pelea.
  Llegar sobrecargado a la pelea se paga en el cardio. El ánimo sube al ganar (más un cinturón) y si
  vas a su esquina, baja al perder, con las lesiones y con cinco meses sin pelear. Por debajo de 20, se
  va a otro gimnasio (te lo dice por mensaje).
- **Promotora y agencia**: la página de hoy abre con **Necesita atención**, lo urgente primero:
  - promotora: caja en rojo o baja, contratos que acaban, la tele que pide más eventos de los que te dan
    tiempo, peleadores que se enfrían, lesionados y falta de cartel;
  - agencia: clientes descontentos, parados cuatro meses o más y contratos que acaban.
  Sin nada pendiente, "Todo en orden".

Pruebas: `test/establo_test.dart` (8), `test/despues_test.dart` (los avisos) y capturas a 360 dp del
inicio del entrenador, el gimnasio de la semana, el parte y la ficha.

**La técnica, una a una (el mismo día).** Aviso del jugador: "la selección detallada, que lo permita en
todos los peleadores; y que también haya en general, para ir más rápido, y que se reparta óptimamente
según las stats más bajas". Ahora:
- todos entrenan como el principal, técnica a técnica (`kSubSkillsByCategory`), con la misma curva
  (`curvaDeMejora`, compartida con `Manager._subSkillImproveChance`), el gimnasio, la dificultad, su
  talento, su visión de pelea, su fatiga y su techo (pasado el techo, al 20%), y las hermanas de la
  disciplina a la mitad;
- el modo general reparte a las dos técnicas más flojas de esa disciplina (`masFlojasDe`), y la fila
  lo dice ("Jab 62 + Ganchos 60 · automático");
- "Detalle" abre todas las técnicas con su valor para elegir una o dos a mano, en cualquiera de los
  tuyos; "Automático" vuelve al reparto;
- al subir la media de una disciplina sube el atributo, sin tocar la visión de pelea de los
  peleadores del mundo. El parte del gimnasio dice cuándo sube un atributo, no cada técnica.

## Cada oficio, con lo suyo (26 de noviembre de 2026)

Aviso del jugador: "siendo entrenador, que avanzar sea general para todos; revisa todos los modos nuevos
y añade al menos diez cosas a cada uno; el agente y el entrenador tienen que ser diferentes porque
hacen cosas diferentes; investiga las competencias de cada rol".

**Avanzar, para todo el gimnasio.** Entrenando ya no sale "Sesión de [peleador]": un solo "Avanzar 2
días" mueve a todos. El principal hace lo que tiene puesto (entrena, su campamento, descansa o se
recupera de baja) y el establo, lo suyo (`_avanzarElGimnasio` en `lib/home/inicio_entrenador.dart`).

**Entrenador** (`lib/entrenador_pro.dart`): lo que hace un entrenador jefe, no un agente.
1. Cuerpo técnico: entrenador de golpeo, de lucha, profesor de BJJ (+25% en lo suyo), preparador físico
   (cansa un 25% menos), fisio (la mitad de lesiones, bajas más cortas) y nutricionista (casi nadie
   falla el peso), cada uno con sueldo mensual. Valen para el establo y para el principal.
2. Normas del gimnasio: familiar (ánimo arriba, algo menos de entreno), equilibrado o estricto (+10%,
   pero rebeldes y showmen lo llevan mal).
3. Química del vestuario (0-100): de ×0,90 a ×1,10 en el entreno; sube con victorias, sparring y
   tiempo; baja con derrotas y con quien se va o despides.
4. Sparring de equipo: dos semanas duras; afina la lectura de pelea y une, pero cansa y lesiona más.
5. Plan de pelea con vídeo para cada rival del establo (presión, contragolpe, derribos, a los puntos):
   el que encaja suma lectura de pelea en la jaula y el que no, resta (de -4 a +6).
6. Pesaje: cansado y sin nutricionista se falla el peso; se pelea con multa del 20% de la bolsa.
7. Campamento fuera para los del establo (Tailandia, Daguestán, Brasil, altura): lo de allí +40%.
8. Sparring invitado para el campamento de alguien.
9. Cinturones de BJJ: azul, morado, marrón y negro por su juego de sumisión, de tus manos.
10. Pedir que cancelen una pelea si no le ves listo (a más de dos semanas).
11. Aconsejar la retirada a partir de los 33; puede acabar entrenando en tu escuela.

**Agente** (`lib/agencia_pro.dart`): negocio y carrera, sin entrenar a nadie.
1. Cláusula de la bolsa al aceptar: doble si gana, prima por finalizar o bolsa fija.
2. Relación con cada promotora: aceptar sube, rechazar o apretar baja; mueve bolsas (×0,8 a ×1,2).
3. Plan de carrera por cliente (título, caja, rodaje): elige a qué altura se buscan rivales y se juzga
   en diciembre.
4. Cambio de categoría: subir (más rápido, pega menos) o bajar (más grande, menos aire); sin ranking.
5. Provocación en redes a uno de arriba: si cuela, la pelea grande (con el campeón, por el título);
   si no, el ridículo y peor relación.
6. Crisis de imagen (pelea en un bar, polémica en redes, positivo): comunicado, abogado o silencio.
7. Línea de ropa para quien tiene seguidores: el 30% de las ventas, cada mes.
8. Conflicto de intereses: la promotora quiere enfrentar a dos de los tuyos; cobras de los dos, pero
   el que pierde te lo tiene en cuenta.
9. Adelantos de bolsa: se devuelven de las bolsas.
10. Visados: fuera de su país, sin asistente, a veces no llega y se cae la pelea.

**Promotor** (`lib/promotora_pro.dart`):
1. Semana de pelea: rueda de prensa (cuesta, vende +12%) y cara a cara caliente (+8%, con riesgo de
   tangana y multa de la comisión).
2. Precio de las entradas: popular, normal o premium.
3. Pesaje: alguien puede no dar el peso (menos con médico): multa y se pelea, o se cancela.
4. Antidopaje propio: cuesta cada mes y da prestigio.
5. Sin él, un ganador puede dar positivo: seis meses suspendido y menos prestigio.
6. Cinturón interino cuando el campeón está lesionado; al volver, se avisa de la unificación.
7. Decisiones polémicas: el público protesta y la revancha vende un 15% más.
8. Plataforma de streaming propia (pide 45 de prestigio): suscriptores con tus aficionados.
9. Fan fest en el país que elijas.
10. Co-promoción con otra promotora de tu nivel: más público, y se lleva el 40% del beneficio.
11. Contenido y documentales: más aficionados cada mes.
Y en Hoy, los avisos de interinos y revanchas.

Pruebas: `test/entrenador_pro_test.dart` (4), `test/agente_pro_test.dart` (6),
`test/promotor_pro_test.dart` (5) y capturas a 360 dp en los tres idiomas de todo lo nuevo.
No se ha jugado en el emulador.

## Cinco más por oficio, un móvil para cada uno y secciones plegables (26 de noviembre de 2026)

Aviso del jugador: "añadamos más características y mecánicas, cinco nuevas para cada modo; mejora
visualmente la interfaz para que con tantas cosas se siga viendo bien y que todo parezca importante;
el móvil cambiará para cada modo, o si eres varias cosas a la vez tendrás más apps".

**Peleador** (`lib/imagen.dart`, app Imagen):
1. Canción de entrada: épica, rap (con carisma), flamenco (en España), rock o sin música. Suma tirón
   y cambia los nervios de la noche.
2. Encuentro con aficionados, una vez al mes: seguidores y tirón, algo de fatiga.
3. Aparición pagada, una vez al mes: dinero según seguidores y tirón.
4. Desconectar de las redes hasta la pelea: menos nervios, pero esos meses no se ganan seguidores.
5. Antidopaje voluntario: más controles por sorpresa y reputación.
Los dos encuentros no se hacen en las dos últimas semanas de campamento.

**Entrenador** (`lib/entrenador_pro.dart`, apps Vídeo y Tu negocio):
1. Estudiar en vídeo al rival de cada uno ($800): +2 de lectura de pelea en la jaula (+3 con el curso).
2. Pruebas de acceso cada dos meses ($1.500): chavales de la zona para fichar.
3. Clases para socios: cuota de $45 por socio; los socios crecen con tu nivel y tus campeones. Quitan
   un 5% de entreno al establo.
4. Cursos: cutman (+6 de curación en la esquina), preparación física (-10% de fatiga), nutrición
   (-30% de fallos en el peso) y análisis de vídeo.
5. Entrenamiento abierto en las cuatro semanas antes de una pelea: seguidores y ánimo.

**Agente** (`lib/agencia_pro.dart`, app Contactos):
1. Cenas con los matchmakers ($1.500, cada dos meses): +8 de relación con esa promotora.
2. Agencia libre: otras promotoras pujan por un cliente del top 10 o con nombre; la prima se reparte.
3. Community manager por cliente ($800/mes): sus redes crecen un 4% al mes.
4. Exhibiciones de grappling para quien tiene más de 100.000 seguidores: bolsa sin tocar el récord.
5. Asesor fiscal ($1.500/mes): a tus clientes les queda más y la relación lo nota.

**Promotor** (`lib/promotora_pro.dart`, app Despacho):
1. Patrocinador principal (desde 30 de prestigio): pone nombre a la noche y paga por ella.
2. Gala anual de premios en diciembre ($15.000): aficionados, prestigio y plantilla contenta.
3. Derechos internacionales por un año (55 de prestigio y tele en casa): más por evento.
4. Guerra de promotoras: a veces otra monta evento en tu país el mes siguiente y te quita un 15% del
   público allí; contraprogramar ($4.000) le da la vuelta.
5. Centro de alto rendimiento ($80.000 y $3.000/mes): tu plantilla mejora y se recupera antes.

**El móvil de cada oficio** (`lib/phone/apps_de_oficio.dart`). Las apps de tu oficio van delante:
- Peleador: Imagen.
- Entrenador: Vídeo (con globo si falta estudiar a un rival) y Tu negocio; sin Esquina, porque la
  esquina eres tú. El inicio del móvil habla del establo (cuántos sois, socios, próxima pelea de uno
  de los tuyos) y lleva tu nombre y tu cargo, no los seguidores del pupilo.
- Si además llevas promotora o agencia: Despacho, Contactos y Cuentas; con la mesa, un acceso a ella.
- La pantalla de los negocios tiene su propio móvil (botón arriba, con globo de pendientes): Diario,
  Cuentas, Despacho, Contactos, un acceso a cada uno de tus otros oficios y Ajustes.

**Secciones plegables** (`SeccionPlegable` en `lib/widgets/kit.dart`): cabecera con icono, título,
una línea que resume lo de dentro y una cifra; en oro si algo pide atención. Se acuerdan de cómo las
dejaste durante la partida. En el ESTABLO: Tu gimnasio (química), Fichar y ojear (plazas) y Tu
carrera (métodos por aprender). En la Empresa de la promotora: El dinero (abierta), Tu gente, El
negocio y Tu sitio. En la Oficina de la agencia: Tu personal, Las promotoras y El dinero (abierta).

**Arreglo general:** el título de `PanelCard` sin cifra a la derecha solo podía usar la mitad del
ancho y se cortaba en tarjetas estrechas ("CLASES PARA S..."); ahora usa todo el ancho.

Pruebas: `test/cinco_por_oficio_test.dart` (5) y `test/apps_de_oficio_test.dart` (3, a 360 dp con
capturas: el móvil de cada oficio, cada app y las secciones). No se ha jugado en el emulador.

## Mensajes como una app de mensajería, prensa como una de noticias (26 de noviembre de 2026)

Aviso del jugador: "mejora mucho las noticias, que sean muy realistas, y los mensajes, que se
parezcan a WhatsApp; que puedas contestar y, según el mensaje, haya varias opciones; muchísimas
posibilidades y que nada sea repetitivo; y mejora igual todo lo que lo necesite".

**Bancos de frases** (`tool/bancos/`): `mensajes.py` y `prensa.py` tienen cada frase en español,
inglés y portugués; `python tool/bancos/generar.py` saca `lib/mensajes_banco.dart`,
`lib/prensa_banco.dart` y `tool/traduccion/bancos.txt` (luego `tool/traduccion/generar.py`). Los
huecos se renumeran por orden de aparición, como los numera el extractor, y el mapa hueco→dato va
en `k...Huecos`. Hoy: 93 bancos de mensajes (unas 390 frases, 27 grupos de respuestas) y 71 de
prensa (unas 290 frases). Las frases se combinan (saludo + cuerpo + cierre; titular + apertura +
desarrollo + declaraciones + ambiente + lo que viene).

**Sin repetir** (`lib/variador.dart`): cada banco recuerda sus últimos índices (casi todo el banco)
y elige entre los demás; la memoria va en la partida (`Manager.frasesRecientes`). Medido: en una
temporada con tres peleas, más del 90% de los mensajes son distintos, y ocho crónicas seguidas
salen con ocho titulares distintos.

**Mensajes** (`lib/mensajes.dart`, `Manager` sección "MENSAJES"):
- Escriben tu madre, tu padre, el grupo Familia, tu entrenador, el grupo El vestuario (con tus
  compañeros de gimnasio si los tienes), el rival, tu agente, el periodista Álex Herrera, tu amigo
  de siempre, tu pareja, números desconocidos (aficionados y gente que molesta) y, entrenando, tus
  peleadores y el grupo El establo.
- Cuándo: tras cada pelea (de 22:00 en adelante), al firmar (entrenador y rival), la semana de la
  pelea (entrenador y vestuario), con cada oferta (agente), en tu cumpleaños y, una semana de cada
  cinco, la vida (una charla de entre semana que no repite las cuatro últimas).
- Contestar (`responderMensaje`): de dos a tres respuestas, cada una dicha de varias formas; tu
  mensaje sale con doble check, y te contestan. Efectos reales: dudas, fatiga, tirón, reputación,
  prensa, dinero (en las cuentas: Gastos personales / Otros ingresos), seguidores, tensión en casa y
  el ánimo y la fatiga de tus peleadores del establo. Dejar en visto, silenciar un grupo y bloquear
  un número. Lo que le dices al periodista sale publicado como exclusiva.
- La app (`lib/phone/app_mensajes.dart`): lista de chats con buscador, filtros (Todos, Sin leer,
  Grupos), avatares, hora, globos y doble check; la conversación con fondo dibujado, burbujas con
  pico, nombres de colores en los grupos, fechas, "escribiendo…" (y los tres puntos, que se paran
  con "reducir movimiento") y las respuestas abajo.

**Prensa** (`lib/prensa.dart`, `lib/phone/app_prensa.dart`, `lib/widgets/prensa_ui.dart`):
- Crónicas con titulares por situación (KO, sumisión, decisión, dividida, título, defensa, pierde
  el título, derrota, empate, sorpresa), apertura, desarrollo, declaraciones del ganador y del
  rival, ambiente, ranking, polémica, bono y lo que viene; reacciones de otros medios variadas.
- Previas con las claves (experiencia, edad), declaraciones de los dos y cierre; fichajes con su
  declaración.
- Las breves (las frases del juego) llevan antetítulo y un párrafo según su tema
  (`categoriaDeBreve`, palabras en `lib/prensa_claves.dart`, fuera de las traducciones).
- Arreglo: la prensa no reconocía los métodos del motor ("DEC", "TKO (Cortes)", "TKO (Toalla)"):
  titulaba "a los puntos" un KO técnico y contaba las decisiones como "en el 3º asalto".
- La app: secciones (Portada, Tu carrera, El mundo), la noticia grande con su foto (dibujada: la red
  de la jaula, el color del medio y las iniciales del protagonista), filas con foto pequeña, logos
  de medio, "Hoy / ayer / Hace N días"; la noticia con firma, tiempo de lectura, declaraciones
  destacadas, cifras, otros medios y más noticias.

**Redes** (`_buildSocialTab` en `home_screen.dart`): perfil con cabecera y avatar, publicaciones
sin cajas, verificado para cuentas grandes, respuestas, reposts, me gusta y visualizaciones (que
salen de los me gusta, no del azar).

Los colores de estas tres apps están en `lib/phone/estilo_apps.dart` (`ChatColors`, `NewsColors`,
`SocialColors`). Pruebas: `test/chat_y_prensa_test.dart` (10, con capturas). No se ha jugado en el
emulador.

## Cuotas realistas y la casa de apuestas (26 de noviembre de 2026)

**Oculta desde el 27 de noviembre** (`apuestasActivas = false` en `lib/apuestas.dart`): el jugador
prefiere no tenerla por ahora. Sin app en ningún móvil, sin veladas ni investigaciones; el código
y sus pruebas siguen (los tests la encienden). Las cuotas realistas sí se quedan.

Aviso del jugador: "ajusta las cuotas, no es normal que haya tantas 1,01 aunque sea muy favorito;
haz una app de apuestas a las próximas peleas de las grandes, para todos los modos; si te pillan
apostando en tu contra y hay indicios de que te has dejado, pueden investigarte; que se parezca a
las casas de verdad y funcione de verdad".

**Cuotas** (`lib/cuotas.dart`): `probabilidadDeGanar` sigue siendo la de verdad (la del motor);
las casas la aprietan (`probabilidadDeLaCasa`: hacia el 50%, como mucho un 86%), ponen su margen
y redondean a la escalera de siempre (`kEscalera`: 1,10; 1,11; 1,83; 2,10; 2,37...). Antes, con
el tope en el 98% y la cuota mínima en 1,01, salía 1,01 a menudo; ahora el favorito más claro paga
1,10 (un -1000) y su rival en torno a 6,00.

**La casa** (`lib/apuestas.dart`, sección APUESTAS de `Manager`, `lib/phone/app_apuestas.dart`):
- OctoBet (inventada) monta veladas de las ocho promotoras activas de más prestigio: la grande cada
  dos semanas, las fuertes cada cuatro, el resto cada cinco; de cuatro a seis peleas reales de sus
  divisiones, la estelar a cinco asaltos y a veces por el título. Nadie sale en dos peleas a la vez,
  y se respeta `puedePelear` (los topes de peleas al año del mundo).
- Al llegar la fecha, cada pelea se disputa con el motor de verdad (`_disputarEnElMundo`): cuenta en
  el récord y el historial de los dos, y la estelar sale en la prensa. Si alguno ya no está o cambió
  de promotora, la pelea se cae y sus apuestas se anulan.
- Mercados: ganador, método (KO/TKO, sumisión o decisión de cada uno), ¿llega a los jueces? y asalto
  en que termina. El método parte de la media del deporte (la mitad antes del límite) y se mueve con
  sus KO, sus sumisiones, su estilo y la mandíbula y la defensa del rival; a cinco asaltos se acaba
  antes más a menudo. Margen de la casa: 5,5% en el ganador, 7% en jueces, 14% en método y 18% en el
  asalto.
- Boleto simple o combinada (hasta ocho selecciones, nunca dos de la misma pelea; otra opción de la
  misma pelea sustituye a la que había), de $10 a $25.000, pago máximo $250.000; la cuota queda
  fijada al apostar. Se cobra solo (cuentas: "Apuestas"). En combinadas, la selección de una pelea
  caída cuenta a 1,00.
- En todos los modos: el móvil del gimnasio y el de los negocios tienen la app (globo con las
  apuestas abiertas). Fuera de la jaula, la casa avanza con `pasarElMes`.

**Tu pelea en la casa:** tu pelea (o la de tu pupilo, entrenando) sale arriba, con un aviso. Se
paga al pelear. La unidad de integridad mira quién apostó qué (`probDeInvestigacion`):
- A tu favor: está prohibido, pero el riesgo es pequeño (del 8% al 35%, según lo apostado frente a
  tu bolsa); si te pillan, multa de la mitad de lo apostado (mínimo $1.000) y advertencia.
- En tu contra y ganas: un 15%.
- En tu contra y pierdes: desde un 30%, más si eras favorito (cuota hasta 1,60, y más hasta 1,30),
  si tiraste la toalla, si caíste en el primer asalto, si perdiste justo como apostaste y según el
  dinero frente a tu bolsa (hasta un 97%).
- Apostar $5.000 o más en tu contra ya sale en la prensa ("movimientos raros en las apuestas").
- La investigación llega como noticia y como mensaje de la Comisión Atlética, y se resuelve en seis
  a trece semanas: archivada (pierdes algo de prensa y reputación), o culpable: sanción de 180, 365
  o 720 días según los indicios (`sancionApuestas`: no puedes pelear), multa de lo cobrado más lo
  apostado, se cae tu pelea, pierdes el cinturón si lo tenías, se van tus patrocinadores, y la
  promotora, la prensa y tus seguidores te dan la espalda.

Pruebas: `test/apuestas_test.dart` (7, con capturas). No se ha jugado en el emulador.

## Peleas de NPC realistas y la liquidación comprobada (26 de noviembre de 2026)

Aviso del jugador: "asegúrate de que las apuestas se resuelvan bien (resultado, método, todo) y
mejora la simulación de las peleas de NPC: que dependan del estilo, las stats, la racha y demás".

**Antes** había cinco maneras de decidir una pelea del mundo que no pasa por el motor: golpeo +
lucha + cardio más un azar de 0 a 40 (las de ranking de cada semana), una recta por nivel (torneos,
campeonato nacional), un 55% fijo (cinturón vacante), y el método salía al azar (32% KO, 20%
sumisión) sin mirar a nadie, en un asalto al azar; las victorias por KO o sumisión ni se contaban en
`kos` y `subs`.

**Ahora** todas pasan por `lib/pelea_rapida.dart`:
- Quién gana (`probabilidadRapida`): la curva del motor (nivel, dudas, racha de victorias, público)
  más el choque de estilos (derribar a quien no defiende derribos), el cardio (mucho más a cinco
  asaltos), la edad a partir de los 34, las derrotas seguidas, los KOs recibidos en las cuatro
  últimas, el óxido de más de catorce meses parado y el empuje de tu esquina si es de tu establo.
  El campeón que defiende tiene un poco de ventaja por la experiencia de los cinco asaltos.
- Cómo (`metodoYAsalto`): el estilo del ganador (sus KO y sus sumisiones sobre la media del
  deporte, su pegada y su suelo) contra la mandíbula, la defensa de derribos, el suelo y el cardio
  del que pierde; con mucha diferencia de nivel se acaba antes, y a cinco asaltos hay más tiempo.
- Cuándo: casi la mitad de las finalizaciones en el primer asalto; los pegadores (potencia 80+),
  aún antes; las sumisiones, algo más tarde.
- El relleno del año del mundo (`sumarPeleasDelAno`) elige antes al rival y saca el método de los dos
  estilos (antes, al perder, al azar). La probabilidad de ganar de ese relleno no se ha tocado: está
  calibrada con el equilibrio de las ligas.

Medido (`test/pelea_rapida_test.dart`, 2.430 peleas de la base): 35% KO/TKO, 18% sumisión, 47%
decisión (la UFC: 32/19/49); el 45% de las finalizaciones en el primer asalto; el mejor gana el 63%
contra el que está cuatro puestos por debajo. Un pegador contra una mandíbula de cristal gana por KO
más de la mitad de las veces; un especialista en sumisiones contra quien no defiende el suelo, más
del 40% por sumisión.

**La casa mira lo mismo:** las cuotas de las peleas del mundo salen de `probabilidadRapida` (estilo,
edad, racha...), no solo del nivel.

**Liquidación, comprobada mercado a mercado** (`test/apuestas_test.dart`, grupo "se paga bien"):
- En cada pelea del mundo, el ganador, el método y el asalto que se pagan son los del récord que
  queda en el historial de los dos; en cada mercado acierta una sola opción, y cada apuesta ganadora
  cobra importe × cuota.
- Arreglos: la descalificación se paga como KO/TKO (como las casas, y así queda en el récord), y una
  pelea sin resultado (NC) del motor anula las apuestas; tu pelea se apuesta con los asaltos que
  tiene de verdad (`asaltosDe`: una estelar sin título también va a cinco).
- Tu pelea, con cada final del motor: KO, TKO por cortes, TKO por toalla, sumisión, decisión y
  descalificación; el empate anula y devuelve, y en una combinada la selección anulada cuenta a 1,00.

## Apps del móvil como las de verdad, segunda tanda (27 de noviembre de 2026)

Aviso del jugador: "ocultemos lo de las apuestas; sigue mejorando el diseño visual de las apps y de
otras herramientas del juego".

- **Banco** (`TarjetaDelBanco`, `MovimientosDelAno` en `lib/phone/apps_utiles.dart`): la tarjeta de
  la cuenta (saldo, titular, número tapado), lo que entra, sale y queda al mes, el detalle de cada
  mes y los movimientos del año con su icono por concepto y una barra de lo que entra frente a lo que
  sale. Las inversiones siguen debajo.
- **Agenda** (`CalendarioDeAgenda`): el calendario del mes con hoy marcado y puntos de color en cada
  día (tu pelea y su pesaje, las del establo, el fin de una suspensión, de un patrocinio o de una
  inversión, el cierre de la temporada); se pasa de mes con las flechas, se toca un día para ver lo
  suyo y debajo sale "Lo que viene". Los meses del juego tienen 30 días; los días de la semana son los
  del calendario de verdad.
- **Logros** (`AnilloDeLogros`, `InsigniaDeLogro`): anillo con el porcentaje, y los logros en
  insignias a dos columnas (conseguidos primero, en oro; los secretos, en morado y sin pistas hasta
  conseguirlos).
- **Marcas**: tu valor para las marcas (seguidores, tirón, prensa), cada contrato con el logo de la
  marca y los huecos libres explicados sin cortarse.
- **Gimnasio**: los niveles de las técnicas salían en inglés ("NATIONAL", "WORLD CLASS", "ELITE");
  ahora en español y traducidos.

Los textos nuevos de la interfaz van en `tool/bancos/interfaz.py`.

## El evento con fecha, la noche pelea a pelea y un solo calendario (27 de noviembre de 2026)

Aviso del jugador: "que hacer los eventos y carteles sea más fácil: poner una fecha e ir avanzando
días, o, si eres entrenador, desde su botón; una pantalla de simulación de tus eventos más
elaborada; meter a tus luchadores más fácil en tu promotora; si pelean en tu promotora, ir a la
esquina o mandar a tu ayudante; y que los modos sean compatibles en el tiempo: es el mismo mundo".

**El evento con fecha** (`lib/noche.dart`, sección "LA NOCHE DEL EVENTO" de `Manager`):
- En Eventos, debajo del recinto, la ciudad y la promoción, se elige la fecha: esta noche o dentro
  de 6, 10, 14, 20 o 28 días (`programarEvento`). Un evento por mes, como antes: los días de un mes
  que ya tuvo evento salen apagados.
- Programado, arriba sale "Tu próximo evento" con la cuenta atrás, el cartel (se puede cambiar hasta
  ese día) y quién va a la esquina de cada uno de los tuyos.
- **Un solo calendario.** Sin carrera (solo negocios), una barra bajo la cabecera muestra el día y
  la cuenta atrás, con "2 días" e "Ir al evento" (`avanzarDosDias`, `avanzarHastaElEvento`); "Pasar
  el mes" también va día a día y se para en la noche del evento. Con carrera (entrenador o
  peleador), el tiempo es el del gimnasio: su "Avanzar" es el mismo avance, y en Inicio sale la
  cuenta atrás y, ese día, "Noche de evento" con "Vivir la noche". El evento también sale en la
  Agenda del móvil.
- Si dejas pasar la fecha sin vivirla, la noche se celebra sola (tu ayudante en todas las esquinas).

**La noche** (`lib/noche_screen.dart`): la cabecera del evento (nombre, recinto, ciudad, fecha) y el
público que entró frente al aforo; el cartel de la primera pelea a la estelar; "Que empiece la
pelea" (unos segundos de "se está peleando…" y el resultado: quién gana, método, asalto, el momento
clave si acabó antes del límite, y lo que dejó: cinturón, polémica, positivo, la esquina); "Simular
el resto"; y al final, las cuentas (beneficio o pérdidas, prestigio, aficionados y cada partida). La
última noche se puede volver a ver desde Eventos. `celebrarEvento` sigue celebrándolo todo de golpe
(lo usa el equipo cuando organiza solo) y calcula exactamente lo mismo: se ha partido en
`prepararLaNoche` (bajas, pesaje y público), `resolverPeleaDeLaNoche` y el cierre de cuentas.

**Los tuyos en tu promotora:**
- Plantilla abre con "Los tuyos" (tu establo, tus clientes, tus ojeados, los ganadores de tus
  series) con un toque para ficharlos, o "Fichar a todos los tuyos"; los que no pueden, dicen por qué
  (contrato con una de las grandes). En la ficha de cada peleador de tu establo, "Que pelee en tu
  promotora".
- Si pelean en tu evento, eliges esquina: tú (por defecto, si tu pupilo principal no pelea ese día)
  o tu ayudante. Contigo, la pelea se juega en la pantalla de combate; con el ayudante, se simula con
  lo del establo (plan, estudio en vídeo, cansancio). Después, como en cualquier pelea del establo:
  ánimo, química, cansancio, baja si cae por KO, victorias del entrenador y tu 10% de su bolsa.

**El mismo mundo para todos los modos:** quien está en el cartel de tu evento con fecha no entra en
las peleas de ranking del mundo ni en la agenda del establo; quien tiene fecha en el establo o es el
rival de tu pupilo no puede ir a tu cartel. Las peleas de tu promotora quedan en el récord y el
historial de los dos, como cualquier pelea del mundo.

Pruebas: `test/noche_test.dart` (6, con capturas): programar y avanzar, la noche pelea a pelea, la
que se celebra sola, guardar, entrenador y promotor a la vez (fichar a los tuyos, su esquina, el
calendario del gimnasio) y una temporada entera con los tres oficios sin que nadie pelee en dos sitios.
No se ha jugado en el emulador.

## Lo que no se salta al avanzar (30 de noviembre de 2026)

Aviso del jugador: "al avanzar hasta el día de la velada, puede que entre medio pelee alguno de los
nuestros; eso no se puede saltar: que te lleve a la pantalla de ir a la esquina o mandar al
ayudante. Igual si avanzo como mánager y hay velada mía. Que no se salte ningún momento clave por
no estar en la pantalla adecuada".

Antes, el avance siguiente lo resolvía solo: `_avanceDelEstablo` mandaba a tu ayudante a la esquina
de lo que tocaba hoy y `_diaDeLaPromotora` celebraba sin ti la noche que ya había pasado. Se veía la
tarjeta en Inicio, pero cualquier botón de avanzar (o "Saltar al combate", que encadena días) pasaba
por encima.

- `Manager.algoDeHoy` (`AlgoDeHoy` en `lib/noche.dart`): la noche de tu evento, una pelea de tu
  establo que es hoy o tu propia pelea (la del peleador o la del pupilo principal).
- **En el gimnasio**, todos los botones que pasan el día (avanzar, entrenar, descansar, la sesión
  jugada, el campamento, la baja, "Saltar al combate") pasan antes por `_paraEnElMomentoClave`: si hoy
  hay algo, te lleva a ello y no avanza. La noche abre la pantalla de la noche; la pelea de los
  tuyos abre una hoja con cada pelea de hoy ("Ir a su esquina" o "Que vaya tu ayudante") que se
  cierra cuando no queda ninguna; tu propia pelea te deja en Inicio con el pesaje. Antes del pesaje
  y de la jaula, la noche y los tuyos van primero (tu pelea también pasa el día).
- **Después de avanzar**, si el día nuevo trae la noche o una pelea de los tuyos, te lleva solo
  (una vez por día). Si salta antes un suceso o hay un resultado por leer, primero eso; al pulsar
  "Entendido", al momento.
- **"Saltar al combate"** se para también en esos días.
- **En los negocios** (sin carrera, el tiempo se lleva desde ahí), la noche de tu evento cambia
  "2 días" por "Vivir la noche" en la barra, y "2 días", "Ir al evento" y "Pasar el mes" llevan a
  vivirla en vez de pasarla. `avanzarHastaElEvento` se para en cualquier `algoDeHoy`, también en la
  pelea de uno de los tuyos antes del evento, sin resolverla.
- La red de seguridad sigue: si una noche queda atrás por un camino que no es un botón (la app se
  cierra a mitad de una pelea, por ejemplo), se celebra sola como antes.

Pruebas: `test/nada_se_salta_test.dart` (6): el modelo, "Ir al evento" que se para en la pelea de
los tuyos, y en pantalla: avanzar con una pelea de los tuyos hoy abre su esquina sin pasar el día,
llegar a ese día te lleva a ella, llegar a la noche te lleva a ella y no se puede pasar sin vivirla,
y en los negocios la barra y "Pasar el mes" llevan a la noche. No se ha jugado en el emulador.

## El tutorial guiado (30 de noviembre de 2026)

Aviso del jugador: un tutorial idéntico al de BeStar Football.

**Cómo es** (`lib/tutorial.dart`, `lib/widgets/tutorial_ui.dart`): la pantalla se oscurece al 72%, se
recorta un foco con marco que late alrededor de lo que toca mirar y sale una tarjeta con título,
"3 / 15", la explicación y "Siguiente" (pasos explicativos, que no dejan tocar lo de debajo) o "toca
aquí" (pasos de acción: el toque llega a la pantalla de verdad y el paso avanza solo cuando cambia la
partida). Lleva solo a la pestaña y baja hasta lo enfocado. "Saltar tutorial" pide confirmación en la
propia tarjeta.

**El guion:**
- El recorrido principal, en la primera carrera: la oferta, la fatiga y la moral, elegir qué entrenar
  y avanzar; luego Inicio, Peleador, Gimnasio, Ranking, el móvil por dentro y Ajustes. Entrenando, la
  semana del gimnasio y el Establo.
- En vivo, una vez cada uno: el primer suceso, el primer campamento, y el primer pesaje con su pelea
  (cartel, campana, vestuario, marcador, relato, táctica, mandos, descanso, final y resultado). En
  BeStar Football el primer amistoso va dentro del recorrido; aquí la primera pelea llega días después.

**Qué se guarda:** como allí, en preferencias y para todas las partidas (`mma_tutorial_visto` y
`mma_tutorial_pase_*`, en `AppPrefs`). Se marca al salir, no al acabar. Borrar la partida en Ajustes lo
vuelve a ofrecer; "Nueva partida" no. Las partidas que ya estaban empezadas no lo sacan. Se repite con
"Tutorial guiado" en Ajustes, dentro de una carrera: entero si está por estrenar; si no, los menús, y
lo que se explica en vivo vuelve a salir.

**Distinto de BeStar Football, a propósito:** saltarlo apaga también lo que se explicaría en vivo (allí
seguía saliendo); los pasos de Inicio esperan a que no haya nada encima; jugando la pelea sin nada que
enfocar no se oscurece la pantalla; y el marco no late con las animaciones apagadas.

Mientras el tutorial está en marcha no salen el anuncio de bienvenida al firmar ni el intersticial, ni
bajan avisos del móvil.

**La guía que ya había** (app Guía del móvil) se queda: es la referencia, por temas; el tutorial es el
recorrido y remite a ella. Lo único que cambia es que, si la primera carrera es de entrenador, sale el
tutorial en vez de abrirse la guía sola. Promotor y mánager no tienen tutorial guiado (en BeStar
Football, el modo corto tampoco): siguen con su ayuda.

Pruebas: `test/tutorial_test.dart` (11, a 360 x 640 dp; con `CAPTURAS=1` deja las pantallas en
`build/capturas/tutorial/`). Jugado en el emulador con el build de publicación, de la bienvenida al
"Tutorial completado" tras la primera pelea.

## Preparado para Google Play (30 de noviembre de 2026)

- **Paquete:** `applicationId` y `namespace` `com.bestar.mma`. Versión 1.0.0 (1), `targetSdk` 36.
- **Consentimiento:** antes, a los 6 segundos se pedían anuncios aunque el formulario siguiera abierto.
  Ahora manda `ConsentInformation.canRequestAds()`: sin consentimiento donde hace falta, ni un anuncio.
- **Recompensados siempre voluntarios** (AdMob lo exige): al firmar salía el vídeo sin preguntar, y la
  ficha del rival y el "0%" de fatiga lo ponían de golpe. Ahora dicen qué dan y se elige
  (`preguntar: true`); al firmar, solo si hay uno listo.
- **Los ID de AdMob:** la app en `android/app/build.gradle.kts`, los bloques en `AdIds`. En depuración
  siempre los de prueba. El AAB no se construye sin los tres ni sin la clave.
- **La clave:** `android/crear_clave.ps1` la crea y escribe `key.properties` sin enseñar la contraseña. La
  ruta de la plantilla apuntaba fuera de `android/`, donde git no la ignoraba.
- **El telón de la pelea** decía quién ganaba antes de leer las tarjetas: a los puntos, "Lo deciden los
  jueces".
- **Ficha de la tienda:** decía "anuncios opcionales" (hay intersticiales) y que el modo entrenador se
  desbloquea (está abierto); corregida. Capturas en los tres idiomas.

## Fuera las apuestas (30 de noviembre de 2026)

Aviso del jugador: "quita los patrocinios de apuestas y todo lo que tenga que ver con apuestas", para la
clasificación de contenido de Google Play. Versión 1.0.0 (2).

- Se borra la casa de apuestas oculta entera (`lib/apuestas.dart`, su app, su sección de `Manager`, lo
  guardado, sus textos y su test). Está en el historial de git hasta el commit 311937c.
- Las cuotas pasan a palabras (`lib/favoritos.dart`, antes `cuotas.dart`): muy favorito, gran favorito,
  favorito, igualada, no eres favorito, el tapado, casi nadie cuenta contigo. Los umbrales de la fama por
  ganar de tapado y perder de gran favorito son los mismos.
- Fuera los tres patrocinios de apuestas del peleador y el sector de casas de apuestas de la promotora.
- Prensa, redes y mensajes: sin apuestas, tampoco en sentido figurado, en los tres idiomas.
- `test/sin_apuestas_test.dart` falla si vuelve algo. Si se vuelve a meter, hay que repetir el
  cuestionario de clasificación antes de publicar.

## Icono nuevo y ficha de la tienda (1 de diciembre de 2026)

Aviso del jugador: "haz un logo más llamativo y con todas las recomendaciones". El icono es un puño con
guantilla que sale de la jaula, en oro sobre rojo: una sola figura, sin texto, contorno grueso, a sangre y
sin esquinas ni sombra (las pone Google). El dibujo es propio y vectorial (`tool/icon/arte.py`, lo pinta
Chrome sin ventana); `build_icon.py` hace tienda, Android (adaptativo, con su fondo) e iOS, y
`build_feature.py` el gráfico de funciones. El lema pasa a "De amateur al cinturón". Ficha reescrita en
`docs/store_listing.md`. Versión 1.0.0 (3). Visto en el emulador.

## Fuera el dopaje y los patrocinios delicados (1 de diciembre de 2026)

Aviso del jugador: "quita el dopaje, cosas que hayamos hablado como patrocinios que den problemas". Con la
tentación de doparse, Google Play preguntaba por drogas interactivas y con premio.

- Se quita el sistema entero: la tentación, el ciclo, los controles, los positivos, la sanción, el
  antidopaje voluntario, los positivos de tu promotora y la crisis de un cliente. Quedan las suspensiones
  médicas. "Tentaciones" pasa a "Escándalos"; el antidopaje propio de la promotora, a "Programa de salud"
  (mismo coste y mismo prestigio); la crisis, a "Entrevista desafortunada".
- Marcas de cerveza, vodka, bodega, CBD y cripto, cambiadas por otras con el mismo pago y reputación. La
  inversión en criptomonedas es ahora "Capital Riesgo", con los mismos números.
- `test/sin_apuestas_test.dart` vigila también esto, en los tres idiomas.

## Las compras (1 de diciembre de 2026)

Encargo del jugador: compras baratas y que renten. Ocho productos (`lib/compras.dart`), sin premios al azar
y sin nada que regale cinturones; el juego se acaba sin pagar.

- Permanentes: Sin anuncios VIP, tres partidas y editor. Se recuperan con "Restaurar compras".
- De usar: van a un saldo del móvil y se gastan al usarlas, así que cerrar la app a mitad de la compra no la
  pierde. Si se borran los datos de la app, el saldo se pierde: lo dicen la tienda y las condiciones.
- VIP no da recompensas sin fin: la de la fatiga y la de la lesión, una vez cada diez días cada una; las demás
  ya tenían tope.
- Segunda oportunidad: `SaveGame` guarda en memoria la partida y el mundo antes de la pelea, y solo los
  escribe si se pierde. La campana de la siguiente pelea lo borra, y la pelea repetida no se repite otra vez.
- Las ranuras dos y tres usan las claves de siempre con `_r2` y `_r3`; la primera no cambia.
- El editor llega al techo de cada atributo, arrastra las habilidades de su disciplina y no deja repetir el
  nombre de otro. Entrenando no se cambia el nombre del pupilo.
- Sin probar con dinero de verdad: hace falta tener los productos creados en Play Console.

Versión 1.0.0 (5). `test/compras_test.dart`.

## Capturas de la ficha y la narración en inglés y portugués (1 de diciembre de 2026)

- 72 capturas con el estilo del icono (`tool/tienda/build_capturas.py`): ocho por idioma, en móvil y en
  tableta de 7 y de 10 pulgadas. La pantalla es la de verdad; los nombres, inventados.
- Al mirarlas salió que la narración del combate se quedaba a veces en español (o a medias: "Ana hace un
  puente with las caderas"): las plantillas no casaban con el reloj delante, ni con la frase del público,
  que ya viene traducida, detrás. `traducir()` separa las dos cosas (`_narrado`).
- Los cortes se elegían en el idioma del jugador y el motor los buscaba en español: en inglés no afectaban
  a la vista ni a la respiración, y en portugués no a la vista. Ahora siempre en español, y se traducen al
  pintarse. "Pómulo" pasa a "mejilla" ("en la pómulo").
- Sin traducir: recinto y mes en la noche de tu evento, "en N días" en la barra del tiempo y el mes de la
  agenda.

## Los packs (1 de diciembre de 2026, versión 6)

- **Pack Leyenda** (permanente, 6,99 €): VIP, editor, tres partidas, 2 rejuvenecer, 3 segundas oportunidades,
  3 puestas a punto y 2 bolsas. Al restaurarlo en otro móvil vuelve solo lo permanente: lo de usar se da una
  vez, al comprarlo (`CompraDeTienda.restaurada`).
- **Pack de combate** (de usar, 2,99 €, repetible): un rejuvenecer, 3 segundas, 3 puestas y una bolsa.
- El ahorro que se enseña se calcula con los precios que da la tienda y sin contar lo permanente que ya se
  tiene (`Compras.ahorroDe`). Si no compensa, no sale.
- Precios bajados por el jugador: editor a 1,99 € y rejuvenecer a 0,99 €.

Revisión de las compras, antes de subir la 6:

- `restorePurchases` de la librería marca como restauradas también las compras sin pagar: se daban gratis.
  `PasarelaReal.aCompra` mira el estado de verdad.
- Si no se puede consumir, se entrega una vez y se reintenta (al arrancar, al abrir la tienda o si la tienda no
  deja comprar). Si no se puede guardar, no se da por cerrada.
- Al usar algo se guarda la partida y después se gasta; un doble toque no gasta dos; puesta y bolsa confirman.
- Lo comprado y sin usar sale arriba ("Lo tuyo, para usar"). Se admiten varias unidades en una compra.
- `Compras.refrescar()` al abrir la tienda: reconecta y recoge lo pagado con la app cerrada.

## Los anuncios, repasados (1 de diciembre de 2026, versión 7)

El promotor y el mánager no enseñaban ninguno; uno que fallaba al cargar no se reintentaba y los cargados
caducaban a la hora sin renovarse.

- Pantalla completa: tras ganar al 45% (antes 30%), al cerrar tu evento al 45% y al pasar el mes en los negocios
  al 35%. Cuatro minutos desde que se cierra cualquier otro, también con recompensa. Ya no sale al crear la carrera,
  ni en las dos primeras pausas de la partida (peleas, eventos, meses: `Manager.pausasVividas`), ni tras perder. Si
  no hay ninguno listo no se espera.
- Con recompensa, nuevos: bonus de la noche (un cuarto de lo cobrado, una vez por pelea ganada), que te busque
  pelea, campaña en redes (3% de seguidores), sesión extra (un punto, entrenando), campaña del evento (10% más de
  demanda) y ojeo exprés. Todos una vez al mes o por evento. El botón no sale si no hay anuncio listo.
- Sin banners ni anuncio al abrir. `test/anuncios_test.dart`.
- Un doble toque no abre dos. Los botones aparecen cuando el anuncio termina de cargar, y no salen con el tutorial.
  Si el pabellón ya se llena, la campaña del evento sube un 10% lo que se paga por entrar.
- Visto en el emulador con anuncios de prueba: el de pantalla completa y uno con recompensa, sin cierres.

En la misma versión: con más compañeros que plazas, el establo enseñaba plazas negativas y dejaba fichar
(`Manager.plazasLibresDelEstablo`, `test/entrenador_test.dart`).

## Rediseño "Fuego y oro" (1 de diciembre de 2026)

Encargo del jugador: "haz el juego con la estética del logo y las capturas; el inicio, que salga el logo; muy limpio
y profesional, que dé confianza".

- Paleta en `AppColors`: de los grises azulados a la tinta vino del icono, oro #FFC21F y fuego. La piel de cada
  promotora se queda.
- El inicio es el logo: fuego, rayos, el puño saliendo de la jaula, BeStar MMA con contorno y el botón de oro.
- Tarjetas con cabecera en su banda, botones con canto, filas con su color, cartel con rayos y filo de oro, marcador
  en metal, barras con línea de oro y el móvil en la jaula del emblema.
- Presentación, telón y resultado con `FondoMarca` y `TituloMarca`.
- Contraste medido: texto >= 12, secundario >= 7, apagado >= 4,5 y cada acento >= 4,5 sobre las cuatro superficies.
- Segunda vuelta ("cambia las formas, la transición entre dar a la app y el inicio"): arranque animado desde el
  icono, transición de página en corte diagonal con filo de oro, botones y selectores en cinta, tarjetas con dos
  esquinas, banda de color con pestaña en los paneles, barras inclinadas, emblemas de doble aro y cabecera de la
  tienda. Se ve en `test/aspecto_test.dart` (`CAPTURAS=1`).

## Diciembre de 2026: paquetes, pesaje y comodidad

Pedido del dueño: "mira los packs de la comunidad, que funcione bien", "mejora el diseño del pesaje, que sea más
interactivo y bonito" y "haz todo el juego más intuitivo, sin quitar cosas, que la página scrollee cuando tenga que
hacerlo sola".

- **Paquetes.** Antes solo se podía pegar o descargar, y el de los nombres reales (791 KB) no cabe en el portapapeles
  de Android. Ahora se elige un archivo, los enlaces de compartir de GitHub, Gist, Drive, Dropbox y Pastebin se
  convierten solos, y "Aplicar a mi partida" recarga la partida: los peleadores solo cambian de nombre al cargarla.
  Probado con el paquete entero: 11.667 peleadores (11.668 desde diciembre), 754 apodos, 38 promotoras, ningún choque.
- **Pesaje.** De dos diálogos a una pantalla. Los textos del pesaje van en líneas: juntos, una plantilla con un hueco
  al final se tragaba el resto sin traducir. `traducir` ahora va línea a línea antes que entera (afectaba a cualquier
  texto de varias líneas en inglés y portugués).
- **Comodidad.** El Inicio sube solo cuando llega o se resuelve una decisión, y te lleva si estabas en otra pestaña;
  tocar la pestaña puesta vuelve arriba; el gimnasio y la mesa tienen su botón fijo; las secciones que se abren, las
  ligas del ranking, la pelea que toca en la noche y lo comprado se traen a la vista; "Ir a mi puesto" en el ranking;
  los avisos de los negocios, fijos arriba; sin nombre, el campo queda listo para escribir.
- **Fallo de antes:** `SeccionPlegable` con "reducir movimiento" usaba `AnimatedSize` con duración cero.
- Pruebas: `test/comodidad_test.dart`, el pesaje en `test/pantallas_360_test.dart` y el paquete real desde su archivo en
  `test/nombres_y_paquetes_test.dart`.

## Arreglos del 2 de diciembre de 2026

- **Torneo de la PFC y Rizen:** sus peleas cuentan en el récord pero no mueven el ranking. Rechazar la pelea del
  cuadro o que se caiga sin pelearse (lesión, peso, cancelada; `GrandPrix.firmada`) te deja fuera, sin otra.
- **Campeonatos nacionales profesionales, quitados:** no existen. Solo se termina el que una partida tuviera a medias.
- **AFL sin ranking:** quien no tenía puesto solo recibía rivales sin puesto y solo entraba ganando a uno con
  puesto: un círculo. Ahora con dos o tres victorias la AFL te da a alguien del #10 al #15, y tres victorias en la
  AFL te meten en el #15.
- **El viaje:** se decidía desde tu país de nacimiento, no desde donde vives; y "saltar al combate" pasaba por
  encima. Ahora desde tu base y el salto se para ahí.
- **Bajas y suspensiones:** "Pasar la baja entera" / "Pasar la suspensión", descansando, parando si llega algo.
- **Avisos y buzón:** un solo aviso en todo el juego (`avisar`), y la app Buzón para lo que no hace falta leer en el
  momento. La prensa ya no baja como aviso a cada paso.
- Pruebas: `test/arreglos_diciembre_test.dart` y `test/comodidad_test.dart`.

## La promotora por pesos (2 de diciembre de 2026)

- **Categorías:** la promotora elige en qué pesos monta peleas (`Promotora.pesos`; vacío en partidas de antes =
  los pesos de su plantilla). Se abren y se cierran (solo sin nadie con contrato); fichar a alguien de otro peso
  lo abre.
- **Plantilla inicial:** al crear la partida, 0, 2 o 4 por peso. Con 4: un nombre de la zona que encabece (hasta
  1.500 por pelea) y tres debutantes baratos (unos 400-450), para que la caja de 20K aguante los primeros
  eventos. Medido en España: debutantes de nivel 52 y cabezas de 63.
- **Fichar:** cada fichable muestra la bolsa más baja por la que firma (`bolsaParaQueFirme`, de la de mercado al
  doble); negociar elige bolsa (de la mitad al triple) y 1, 3 o 5 peleas, con el interés al momento.
  "Completar hasta cuatro" llena un peso.
- **Ranking de tu promotora:** cada peso se ve ordenado (campeón; luego racha contigo, récord y nivel).
- **El título:** tres victorias seguidas contigo (dos con el cinturón vacante) y pide pelear por él; cada mes
  sin dárselo, -4 de ánimo. Un campeón seis meses sin pelear contigo da aviso.
- **Agencia:** puede nacer con dos clientes jóvenes de récord ganador y pesos distintos.
- Pruebas: `test/promotora_inicial_test.dart`.

## El mundo con gente de verdad (3 de diciembre de 2026)

El jugador: "que todos los que lleguen a la UFC y a las ligas grandes vengan de otras y no sean inventados, al
menos hasta que tenga que crearlos la máquina porque todos los de verdad ya se han retirado; que tengan potencial y
se muevan de ligas realistamente".

- **Quién es creado:** `Fighter.creado` marca a quien no viene de la base (promesas, relleno, fichajes de fuera).
  Se guarda (columna 30 del mundo); en partidas de antes se deduce al cargar comparando con la base.
- **En las grandes no se crea a nadie, nunca:** `minimoDePlantilla` es 18 (como la UFA) en toda liga de prestigio
  48 o más; antes, 50, y al nacer el mundo había unos 1.300 inventados con carrera en las grandes (329 en la M-2).
  Ahora, si una grande tiene menos de 18 reales (la M-2, el pesado de Oni), `rellenarPlantillasDelMundo` asciende a
  los mejores sin puesto de las ligas de debajo, y son las menores las que se rellenan. `fichajeDeFuera` ya no
  existe. El jugador: "que se creen en ligas menores y vayan ascendiendo a las mayores, que empiecen de 0".
- **Los creados nacen abajo y con 0-0:** cada año, solo en las regionales (`nuevaPromesa`): una de cada treinta es
  una joya y una de cada siete tiene techo alto. Los únicos creados con carrera son el relleno de las ligas menores
  al nacer el mundo (una liga entera de 0-0 no existe).
- **La joya, con techo de campeón (87-96) aunque nazca en la AFL.** Con el techo sacado de su nivel, una joya de 55
  se quedaba en 85-90 y, al retirarse los de la base, el mejor de un peso de la UFA bajaba a 88 (el jugador: "no
  quiero un campeón de la UFC con 77"). Medido en veinte años, el mejor de cada peso de la UFA: 93,9 de media al
  empezar, 92,7 en el bache de los años 4-8 (ningún peso por debajo de 89,9) y 94,1 a los veinte; el top 5, de 91,9
  a 92,5.
- **Se reponen fichando:** tope de fichajes por división y año de un sexto de la plantilla (12 o más en la UFA, 8
  en las demás grandes). El tope de salidas de una división es uno de cada doce al año y ahora se cumple de verdad
  (antes se miraba al hacer la lista, y la ACL se llevaba once del wélter de AMK en un año). De una liga sin nombre
  (AFL, WOW...) las grandes se llevan uno por peso y año, para que la AFL siga nutriendo a WOW. Si con eso no llega,
  las grandes miran en cualquier liga con nombre de debajo, de cualquier región.
- **Si falta gente, se ficha más abajo:** una grande por debajo del 88% de su plantilla ficha a quien esté a cinco
  del nivel en cualquier liga con nombre de debajo que vaya sobrada; por debajo de 18, a diez y en cualquier liga.
  La Contender (DWC) prueba a prospectos (29 años o menos, 4 victorias, 2 derrotas como mucho) de las regionales y
  las medianas; antes se llenaba solo de inventados.
- **A igualdad, el real:** +1,5 de atractivo a los de la base al fichar.
- **Potencial según el perfil:** `asignarProyeccion` adelanta la tirada a quien ya está alto para su edad y gana
  (hasta 30 puntos) y la atrasa a quien acumula derrotas (hasta 15).
- **La barbilla se gasta:** cada derrota por KO del mundo quita un punto de mandíbula (70% pasados los 30, 45%
  antes; mínimo 30).
- **Medido, 20 años:** todas las ligas se mantienen cerca de su plantilla (UFA 620 de 664, ACL 736, Cage Warlords
  460 de 461, WOW 400); el mundo, 14.793 de 14.747. Creados en las grandes: ninguno (antes, cientos: en seis años
  120 en la UFA y 212 en la M-2). Las medias se mueven entre -1,2 y +4,4 (Oni, como antes). Siempre hay de 40 a 55
  invictos con cinco victorias o más (el mejor, 10-0 o 12-0). Los de la base se van retirando: a los seis años son
  el 75% de la UFA; a los doce, 375 de la UFA nacieron con 0-0 en una liga menor; a los veinte, casi todos.
- Pruebas: `test/mundo_real_test.dart`; `test/plantillas_test.dart` da un 15% de margen a las grandes.

## Ocho propuestas nuevas (diciembre de 2026)

De una lista de diez, el jugador eligió todas menos el modo legado y el árbitro: "hazlos todos menos 7 y 9; lo
que sí puede pasar es que tu hijo se haga peleador y seas su entrenador".

- **Las grandes vienen a por tus estrellas** (ya existía vender o no): ahora también **retenerle** (su bolsa sube
  al 140% o al 120% de la de mercado, lo que sea más, y +10 de ánimo) o **una última pelea en casa**: tiene cuatro
  meses para despedirse, esa noche vende un 25% más y después se va cobrando la rescisión; si no pelea, se va igual.
- **La cara de la promotora:** con ella en el cartel se vende un 10% más, y un 5% más por victoria seguida (hasta
  +35%). Si gana, llega un 2% de aficionados; si pierde, se va un 4%. Pide un 20% más al renovar.
- **Torneo propio:** cuadro de 4 u 8 de un peso (1 contra 8, 4 contra 5...), ronda a ronda en tus eventos; la
  propuesta de cartel mete primero los cruces. Vende un 15% más (la final, un 30%). Si uno se va, su rival pasa sin
  pelear. El ganador cobra el premio de tu caja (`premioDelTorneo`), sube a racha 3 (pide el título) y la promotora
  gana 2 de prestigio.
- **Metas** (15 de promotor y 10 de agente): se miran cada mes y tras cada evento; dan dinero (a la caja o a tu
  cuenta) y prestigio o fama. Una partida de antes cobra de golpe las que ya tenía cumplidas.
- **Vender el negocio:** promotora = caja − deuda + 2 por aficionado + prestigio² × 100 + 4 eventos de tele + 3
  bolsas de mercado de cada uno de los tuyos + 20.000 por campeón. Agencia = fama² × 150 + 24% de las bolsas de tus
  clientes × comisión + títulos y patrocinios. Cerrar o vender deja una línea en tu legado.
- **Kickboxing:** llama a pegadores del top 10 de ligas de prestigio 60 o más (50.000 seguidores, golpeo 70 y 5 más
  que la lucha); bolsa de 250.000 a 2 millones; tres asaltos de tres minutos en Ámsterdam. El golpeo de MMA vale
  más que en el boxeo (dos puntos de rebaja, no cinco): medido, se gana entre un 8% y un 60%.
- **Retos de la semana:** tres por semana de verdad (cambian el lunes), de lo que haces: pelear, tu promotora, tu
  agencia o tu establo. El premio va con lo que se mueve en tu carrera (la mitad de la bolsa base de tu liga, o 400
  por punto de prestigio), doble en los de una vez.
- **Tu hijo, peleador:** al cumplir 18, cuatro de cada diez. Debuta con 0-0 en la liga regional de tu país (la de
  menos nivel con más paisanos), con techo de 78 a 96 según lo bueno que fuiste. Si entrenas, entra en tu establo
  aunque esté lleno; si no, en tus oficios te pregunta si le entrenas. Las partidas de antes no sabían cuándo nació
  cada hijo: se supone que el año en que se cargan.
  Dentro del modo entrenador (el jugador: "que sea dentro de modo entrenador"): el entrenador que empieza de cero, a
  partir de los 30, tiene un hijo de 2 a 16 años (y a veces otro), que la tarjeta del establo enseña desde los 8; al
  cumplir 18 y querer pelear entra en tu establo, marcado "TU HIJO". Sin pupilo, tus hijos que pelean salen los
  primeros al elegirlo ("TU HIJO · LLEVA TU APELLIDO"), delante del ahijado (`Manager.tusHijosLibres`).
- **Resumen animado:** botón "Ver el resumen" en los momentos clave del resultado. Rehecho a petición del jugador
  ("que sea muy visual además de que se vean las frases"): el octágono de lado, con público, focos, malla y la lona,
  y dos luchadores con esqueleto (cabeza, tronco, brazos con guantes, piernas, calzón) en tu color y el del rival. Cada
  tipo de momento es un guion de posturas con su tiempo: la caída (jab, gancho, sentado y se levanta), la paliza
  (combinaciones con patada), los derribos (entrada, le levanta, le estampa y castiga desde arriba), la sumisión
  (al suelo, la espalda y el cuello; se escapa o golpea la lona), el KO (cámara lenta hasta la lona) y la decisión
  (campana, el árbitro entra y levanta un brazo, o los dos si es empate). Encima: estrella y chispas en cada golpe,
  polvo al caer, estela en lo rápido, la cámara que se acerca y tiembla, la cinta del momento, el sello grande del
  final (KO, TKO, SUMISIÓN, DECISIÓN, EMPATE) con rayos y confeti si ganas, y sonido y vibración en lo gordo. Si el
  momento es del rival, la escena se da la vuelta: tú sigues a la izquierda. La frase va en el rótulo de abajo con el
  asalto; arriba, el avance como en las historias; "Repetir" vuelve al primero. Con reducir movimiento, cada momento
  se queda en su instante más fuerte (`ResumenAnimado.instanteFuerte`), sin temblor ni sonido.
  Segunda pasada ("que se vean las sumisiones y todo mejor"): el final se cuenta con el arma de la pelea
  (`FightEngine.armaDelFinal`, que `resultado.dart` pasa como `arma`). Cinco llaves con su entrada y su postura:
  mataleón (a la espalda), llave de brazo (se tira atrás con el brazo estirado entre las piernas), triángulo (desde
  la guardia, la cabeza atrapada entre las piernas), guillotina (de pie, le caza el cuello al entrar) y kimura (boca
  abajo, el brazo a la espalda). En la articulación atacada late un brillo rojo y un aro que se llena con la presión;
  al rendirse, la mano golpea varias veces. Los intentos de en medio cambian de llave según el momento. Los KO, por
  golpe: cruzado, gancho, uppercut, codo, patada a la cabeza (cae como un árbol), rodillazo en el clinch (cae boca
  abajo); al hígado y la patada baja se derrumba poco a poco y el árbitro entra a parar (TKO); el ground and pound,
  derribo, golpes desde arriba y el árbitro. Debajo del sello, la cinta con la llave o el golpe. Las caídas de en
  medio alternan gancho, patada y uppercut. Calidad: cada golpe fuerte se queda clavado 85 ms (la duración total no
  cambia, `_Guion.tDe`), estela del puño o el pie rápido, y volumen en los cuerpos (sombra abajo, brillo con la luz
  de los focos, brillo en guantes y cabeza). Las posturas de las llaves se sacaron con un visor por objetivos (dónde
  va cada mano y cada pie, cinemática inversa de dos huesos) y se comprobaron en capturas y en el emulador.
  Tercera pasada ("movimiento más realista y personajes mejor"): el movimiento sale de `_Movimiento`, que se calcula
  una vez por momento a pasos de 4 ms y luego se lee (determinista). Cada ángulo va colgado de un muelle amortiguado
  (`_muelles`: el tronco y los brazos con inercia, la cabeza suelta que latiguea, las piernas firmes) que mira un poco
  por delante de la clave para que el puño llegue a tiempo; enredados en una llave, los muelles de brazos y cabeza
  van más firmes. Cada golpe da un tirón a la cabeza, el tronco y los brazos del que lo recibe (la reacción física de
  los juegos de lucha); contra la lona, la cabeza rebota. De pie, los pies pisan: se quedan clavados hasta que el
  cuerpo se aleja y entonces dan un paso con su arco, con la pierna resuelta por cinemática inversa
  (`_piernaHasta`); la punta del pie apoyado queda plana. De pie respiran: rebotan sobre las rodillas y la guardia
  se mueve. El golpe que acaba un final va a cámara lenta (al 40 %, con franjas de cine) además del parón; el reloj
  es un mapa por tramos (`_Guion.tDe`/`realDe`) y la duración total no cambia. Los luchadores: piel y pelo que salen
  del nombre (cinco tonos, seis peinados, barba; si los dos se parecen, el rival cambia de tono), pantalón ancho y
  guantes de MMA del color de su esquina, contorno teñido de ese color, músculo (cuádriceps, gemelo, bíceps,
  deltoides), tronco con pecho y cintura, pies con talón y cara de perfil (mandíbula, nariz, oreja, ojo, ceja y
  boca) que cierra los ojos con el golpe, en la llave y al quedar noqueado. El árbitro va de camisa y pantalón
  oscuros. Sombreado por pieza con la luz de los focos; el sudor salta con cada golpe hacia donde va. Fuera los
  fantasmas de cuerpo entero; la estela del puño solo al pegar. Comprobado en tiras de fotogramas de cada escena y
  en el emulador; en pruebas, unos 40 ms el cálculo del momento y 4-6 ms por fotograma (en depuración).
  Cuarta pasada ("muy profesional y acorde al nivel de la app"): el resumen se ve como una retransmisión con la
  marca "Fuego y Oro". Arriba, una placa por esquina (`_placa`: cinta inclinada con el relieve de los botones, la del
  que actúa encendida y la otra apagada) y en medio la insignia de oro con VS (`_Insignia`); la barra de momentos,
  con el actual en oro. Abajo, un rótulo de tele: el bloque del ASALTO con relieve y la línea de oro encima, y el
  texto que entra cuando sale el anterior. Durante la cámara lenta, la marca REPETICIÓN con punto rojo. El pabellón:
  estructura de focos con seis lentes y sus haces, anillo de LED con chevrones, nueve gradas de público con caras
  iluminadas y flashes, bruma, y siluetas del público delante, abajo; todo con paralaje según mueve la cámara. La
  jaula va en oro (`_Escena.jaulaDeOro`) y la lona lleva el logo BESTAR, foso de luz y tira de LED de fuego delante.
  Los luchadores llevan luz cenital de contra (`_cenital`). Al pasar de un momento a otro cruza la cortinilla de la
  marca (`_pasaLaCortinilla`: franja de fuego con rayos, malla, filos de oro y el emblema), medio segundo. Visto en
  tiras de fotogramas y en el emulador con la APK de demostración; el rendimiento en un móvil real no se ha medido.
  Las rodillas solo se doblan hacia delante (`_rodillaNatural`, al montar el esqueleto): la pierna de atrás de la
  guardia y de casi todas las posturas de pie estaba definida con la rodilla hacia atrás. Como muslo y espinilla
  miden lo mismo, basta con repartir la flexión a los dos lados de la línea cadera-pie y el pie no se mueve; de pie,
  la rodilla nunca va bloqueada (6° como mínimo).
  Quinta pasada ("un paso grande más en los personajes y el entorno"): los luchadores se dibujan con el estilo del
  puño del icono. Cada capa (pierna, brazo, tronco, cabeza, pantalón, guante) se pinta como una sola forma con
  contorno de tinta y tres tonos planos: el filo de luz cálido arriba, el color y la franja de sombra hacia el
  vino (`_capa`, `_sombrear`: la forma corrida hacia la luz y en sentido contrario), así que ya no se ven juntas en
  rodillas ni codos. Más cuerpo (pecho, dorsal, deltoides, gemelo), pantalón con franja lateral, guantes con
  nudillos, dedos, cincha y brillo del cuero, ojo con blanco y pupila, oreja dibujada, pelo con brillo y el
  protector de la boca, del color de la esquina, cuando duele. El entorno: las gradas se pintan una vez por tamaño
  de pantalla y desenfocadas como en la tele (`_lasGradas`, `toImageSync`), con pasillos y escaleras con luz;
  los flashes, desenfocados; polvo flotando en los haces; la reja con malla en sombra y brillo, almohadillas
  con la jaula de oro en cada panel, postes acolchados con banda de oro y larguero con luz; la lona más clara en el
  centro, con la línea de dentro y dos emblemas; la sombra de cada pie en la lona y el público de delante fuera
  de foco. Visto en tiras de fotogramas y en el emulador; el rendimiento en un móvil real no se ha medido.
  Sexta pasada ("que no parezcan muñecos de IA, mejor pelo y de todo"): ilustración de cartel de pelea en vez de
  pegatina. El sombreado (`_sombrear`) funde la sombra con el color (la forma corrida y desenfocada), deja el filo
  de los focos del lado de la luz y, en el borde de la sombra, la luz de contra color brasa del anillo del
  pabellón; los focos caen desde arriba (`_caida`: lo cercano a la lona, más oscuro). El contorno es fino del lado
  de la luz y grueso del otro (`_alContorno`). La cabeza es un perfil de verdad (`_perfil`: frente, arco de la
  ceja, nariz, labios, barbilla y mandíbula) con cuenca del ojo, ojo en almendra con iris y párpado, ceja gruesa,
  surco de la nariz, oreja (de coliflor en algunos) y mejilla que se enrojece con el golpe. Ocho peinados hechos
  de mechones sobre el cráneo (`_melena`, `_nacimiento`): rapado con grano y degradado, corto con flequillo,
  calvo con brillo, cresta, moño, rizos, trenzas pegadas y coleta, todos con vetas de brillo hacia los focos; y
  barba (sombra, perilla o completa). Seis pieles y seis colores de pelo (rubio y pelirrojo, solo en pieles
  claras). Tatuajes según el nombre (tribal en el hombro, frase en el antebrazo, pecho), pies descalzos con
  forma (`_pie`), guantes abiertos con los dedos fuera, músculos y sudor con trazos de pincel (`_trazo`). Visto
  en tiras de fotogramas a triple resolución y en el emulador; el rendimiento en un móvil real no se ha medido.
  Séptima pasada ("golpes y llaves que se vean bien, que agarre el brazo bien; pantalones rectos por arriba"):
  contacto de verdad. Cada golpe va a la superficie que toca (cara, mentón, pecho, hígado, muslo), elegida por
  cercanía en el instante del impacto, y el puño o la tibia llegan con cinemática inversa de dos huesos
  (`_dosHuesos`, `_Toque.llevar`) sin estirar los huesos; si golpea con el brazo o la pierna de atrás, ese miembro
  se pinta delante (`atrasDelante`). Las llaves cogen lo que tienen que coger con `_Agarre` (parte, sitio del
  otro, ajuste, codo, si va encima y cuándo `suelta`) dentro de una ventana `_Agarres`; la mano que agarra se
  pinta encima de lo agarrado (`guantesEncima`). Mataleón y guillotina: del que aprieta solo se ve el brazo hasta
  el codo (`soloHombro`), el antebrazo rodea el cuello por detrás y tapa parte de la cabeza; en el mataleón, el
  que lo sufre tira con las dos manos del brazo que le ahoga hasta que golpea para rendirse. Llave de brazo
  rehecha: el que la hace, tumbado de espaldas con la cadera en el hombro del rival, las piernas sobre el pecho
  (pies con `_Parte.pieD`/`pieT`) y la muñeca cogida con las dos manos contra su cuerpo; el brazo estirado y la
  cara del que la sufre, por encima de las piernas. El pantalón es la envolvente convexa de cintura, bajo y
  cadera (`_envolvente`), recto por arriba con cualquier ángulo del muslo, y lo que la pierna asoma por encima
  de la cintura dentro del tronco se recorta. Visto en fotogramas y en el emulador (demo del resumen).
- Tests que se ajustaron en la pasada completa: las metas pagan a la caja (`despues_test`, `cinco_por_oficio_test`
  las dan por cobradas antes de medirla); el aviso fijo de arriba tapa lo que queda pegado al borde, así que
  `nada_se_salta_test` y `pantallas_realismo_test` centran el botón antes de tocarlo; y `noche_test` monta la
  temporada con dos categorías y `completarElPeso`, porque con la promotora por pesos fichar "a los cuatro primeros"
  ya no casa carteles.
- Pruebas: `test/promotora_mas_test.dart`, `test/kickboxing_test.dart`, `test/retos_test.dart`,
  `test/hijo_peleador_test.dart`, `test/resumen_animado_test.dart` (con `CAPTURAS=1`, PNG en `build/capturas/resumen/`).

## Veinte más de realismo, cinco por oficio (3 de diciembre de 2026)

El jugador pidió cinco ideas de realismo más por modo y luego: "haz todos menos el 3, que te castiguen si fallas
mucho pero que no te rescindan salvo un caso extremo que no des 4 o 5 veces". Todo en `lib/realismo.dart` (sin
interfaz); `Manager` lo engancha en la sección "VEINTE MÁS DE REALISMO", las apps de cada oficio lo enseñan
(`lib/phone/apps_realismo.dart`, `part` de `apps_de_oficio.dart`) y `test/realismo_test.dart` lo prueba.

**Peleador**
- **Estatura, envergadura y guardia:** salen del nombre de siempre (`nombreOriginal`), así que no se guardan y son
  las mismas en todas las partidas. Estatura = media de la categoría (de 163 en paja a 192 en pesado) ±6 cm;
  envergadura = estatura −3 a +10; zurdo, uno de cada cinco. En tu pesaje: +1 de golpeo por cada 4 cm de
  envergadura de más (hasta ±3); zurdo contra diestro +2, diestro contra zurdo −1, solo esa noche. En el mundo,
  `ventajaFueraDelNivel` suma 0,15 de nivel por cada 10 cm y ±0,2 por la guardia, y `_disputarEnElMundo` sube el
  golpeo del más largo y del zurdo durante la pelea. Se ven en la ficha (chips), en el cara a cara (ALTURA,
  ALCANCE, GUARDIA) y en la app Imagen.
- **Pelear lesionado a escondidas:** si una lesión de entreno de hasta 6 avances tiraría tu pelea, sale el suceso
  "Callar y pelear" / "Decirlo". Callando: en la revisión del pesaje el médico lo ve una de cada cuatro (se cae la
  pelea, baja de 2 avances más, −3 de reputación y −10 de satisfacción de la promotora); si no lo ve, peleas con
  −(2 + baja) de golpeo, cardio y barbilla (entre 3 y 8). Después, entre un 25% y un 60% de que empeore (baja ×3).
  La decisión pendiente se guarda y se vuelve a preguntar al cargar.
- **El peso con memoria** (la versión del jugador): cada promotora apunta tus pesos fallados (`fallosConLaPromotora`,
  se olvida uno al año). El 1.º y el 2.º, como siempre (al 2.º ya te subían de categoría). El 3.º: +15% de multa y
  sin pelea por el título hasta dar el peso dos veces seguidas (la promotora no te da al campeón, tampoco en la
  oferta de última hora). El 4.º: +25% y último aviso. Solo el 5.º rescinde: en el acto si no hay pelea, o después
  de pelearla. Si vuelves algún día, llegas con dos apuntados.
- **La ropa de las grandes:** en la UFA y la PFC tus marcas pagan como mucho el 75% (no salen en la jaula) y la
  promotora paga por pelea según las que llevas con ella: 4.000 hasta 3, 5.000, 10.000, 15.000, 20.000 y 30.000
  desde la 21; el campeón, 40.000. La PFC paga el 40% de eso.
- **El idioma:** pelear en un país con otro idioma (inglés, portugués o español) sin hablarlo cuesta 400 de
  traductor y deja el 80% de los seguidores ganados esa noche; hablándolo, el 125%. La academia cuesta 180 al mes
  y avanza de 10 a 18 puntos al mes según el carisma (100 = te defiendes).

**Entrenador**
- **Dos del establo en el mismo peso:** al buscar rival, un 12% de las veces la promotora quiere cruzar a dos de
  los tuyos de su liga y su peso. Aceptar: se pelean, cobras tu parte de los dos y la química baja 12. Subir a uno
  de peso: empieza sin ranking en la categoría de arriba. Negarte: −3 de ánimo a los dos.
- **Circuito amateur:** solo para los que no han debutado, 250 la inscripción, un torneo cada dos meses. Cuatro
  rondas cada vez más duras: oro, plata o bronce; con dos victorias o más, +1 de lectura de pelea. El palmarés
  (oro 3, plata 2, bronce 1) sube hasta un 50% sus primeras bolsas como profesional.
- **Becas:** hasta tres, 300 al mes cada una. El becado no se va aunque esté hundido y, si llega al top 15 o al
  cinturón, trae 12 o 40 socios (una vez cada cosa).
- **Patrocinador del gimnasio:** desde nivel 2, una marca puede ofrecerse (12% al mes): 400 + 250 por nivel + 600
  por campeón al mes. Cada victoria de los tuyos la contenta (+4, +10 si es por el título) y cada derrota −6; por
  debajo de 25, se va.
- **Visados:** fichar a alguien de fuera (sin contar la UE entre sí) le deja tres meses entrenando a la mitad; un
  gestor (900) lo deja en uno.

**Promotor**
- **Asociación de peleadores:** con 8 en plantilla y 25 de prestigio, un 10% al mes de que pidan más (como mucho una
  vez al año). Aceptar: bolsas +8% y +6 de ánimo. Negociar: +4%. Ignorar, o no contestar en un mes: dos meses de
  huelga (−10 de ánimo y en cada pelea un 22% de que alguien se niegue).
- **Piratería del PPV:** se come un 20% de las compras; con el servicio antipiratería (2.500 al mes), un 6%.
- **Ranking oficial:** lo votan los periodistas (`puntosParaElRanking`: media + 3 por victoria seguida + medio por
  victoria, hasta 20). La propuesta de cartel lleva al primero contra el campeón. Poner por el título a quien no
  está entre los dos primeros quita 12 de credibilidad (sube 1 al mes); la demanda va de ×0,9 a ×1,1 con ella.
- **La estelar se cae:** la primera pelea del cartel se cae 1,6 veces más que las demás. Si se cae, la tele paga el
  70% y se devuelve el 12% de las entradas.
- **Acuerdo de ropa:** desde 30 de prestigio, una marca puede querer vestir a la plantilla (prestigio × 120 +
  plantilla × 150 al mes). A cambio, tus tres mejores pierden 2 de ánimo al mes.

**Agente**
- **Agencias rivales:** sustituyen al robo silencioso de antes. Cada mes, según lo contento que esté (2%, 6% o 14%),
  otra agencia tienta a un cliente que valga más de 30.000. Tienes hasta que pase el mes: un detalle (1.500,
  +10), bajarle tres puntos de comisión (+5) o ignorarlo (se va con un 15-70% según lo contento que esté). Tú
  también puedes tentar a los buenos de otras: 3.000, una vez al mes, con más éxito cuanta más fama.
- **Licencia por país:** EE.UU. (4.000 y 1.200 al año), Brasil (1.500 y 500) y Reino Unido (2.000 y 600). Sin ella,
  un intermediario se lleva el 35% de tu comisión de las peleas de allí.
- **Ley de protección:** en EE.UU. y Reino Unido la comisión tiene tope del 20% y las bolsas son públicas: si cobra
  menos del 85% de lo de su puesto, −4; más del 115%, +3.
- **Tu agenda:** ir a la semana de pelea de un cliente cuesta 1.200 y da +6 de satisfacción y +2 de lectura de pelea
  esa noche; solo una por mes. Faltar a su pelea por el título, −8.
- **La retirada:** plan de retirada a 250 al mes. Al retirarse, con plan, +3 de fama; sin él, un 20-35% de que
  acabe sin nada y hable mal de ti (−2).

Tests que se ajustaron en la pasada completa: `agencia_pro_test` (la comisión de una pelea pactada se mide con
licencia en todas partes, porque sin ella el intermediario se lleva el 35%, y atendiendo al cliente si otra agencia
lo tienta: sin contestar, un 5% de las veces se iba antes de pelear) y `promotora_pro_test` (si se cae la estelar,
la tele paga el 70%). Los de peso no hizo falta tocarlos: la rescisión solo llega al quinto fallo con la misma
promotora y esos tests no pasan de ahí. Nuevo: `realismo_test` (13 casos).

### Lo que se quitó y se movió (3 de diciembre de 2026)

- **Fuera los retos de la semana** (petición del jugador): `lib/retos.dart`, su tarjeta y su test. Las partidas
  guardadas con `retos` y `marcas` cargan igual: esas claves se ignoran.
- **La tienda, fuera del móvil:** la bolsa dorada junto al engranaje, en la barra de arriba del gimnasio y en la de
  los negocios. El paso del tutorial de los ajustes enseña los dos.
- **Peleador y promotor a la vez:** quien vuelve de la retirada con la promotora abierta abría la partida en los
  negocios y "Peleador" no llevaba a ninguna parte (intentaba volver atrás sin nada detrás). Ahora la partida se
  abre en la carrera, la etiqueta de la liga es el selector de rol y, desde los negocios, "Peleador" abre la carrera
  si no hay nada detrás (`rol_peleador_test`).

### El dinero, con sentido (8 de diciembre de 2026)

Aviso del jugador: "al final, cuando ya tienes bolsas muy grandes, el dinero no sirve para nada y lo tienes ahí
acumulando" y "algunas bolsas de algunas promotoras pequeñas pagan demasiado". Medido con carreras simuladas
(`tool/sim/carrera_dinero_test.dart`, el peleador fuerte de `economia_test`): quien llegaba a la UFA juntaba de
10 a 24 millones en doce años y gastaba menos de 100.000 al año (gimnasio, coste de vida, médico). Además, la
clínica del móvil vendía "+2 de barbilla máxima" por 15.000 y "+5 de cardio" por 3.000 sin límite: con dinero
sobrante, la edad y los nocauts dejaban de existir.

**Bolsas de las pequeñas** (la pelea entera, ganando; `lib/league.dart`). Iban en escalera con el prestigio
(2.200 en Mangu, 7.000 en la LFA). En la realidad un debutante regional cobra de 500 a 2.000 por presentarse y otro
tanto por ganar, y un veterano de las mejores regionales, de 3.000 a 10.000 (las búsquedas no dieron tablas
oficiales de cada promotora: es el rango que publican las fuentes de pagos del MMA y lo que se sabe de la Brave y
la Cage Warriors). Ahora: WOW 1.000, AKL 1.200, Mangu 1.200, Alash 1.300, Jungle (SLV) 900, Naiza 1.400, JCK 1.300,
Shooto Brasil 1.000, Shooto 1.400, Octagon 1.500, Black Combat 1.300, Open FC 2.000, DEEP 1.600, Cage Fury 2.400,
Road FC 2.200, Pancrase 1.800, Fury 2.200, Ares 3.000, RCC 3.000, Hexagone 2.500, FNC 3.000, Brave 4.500, LFA 4.500,
Oktagon 6.000, M-1 5.000, UAE Warriors 6.000, AMC 7.000, Cage Warriors 6.500, KSW 12.000. AFL, Combate Global y la
élite no cambian. Las partidas empezadas: el contrato en curso se respeta; la renovación ya cae bajo el techo nuevo.

**En qué se gasta** (`lib/cuerpo.dart`, `lib/campamento_de_elite.dart`):
- **Servicio médico** al mes: fisio 1.500, equipo médico 6.000, centro de alto rendimiento 20.000. Rinde con la
  continuidad (6 meses para rendir entero; cambiar pierde la mitad; sin pagar, se va). Frena el 15/30/45% del
  declive de la edad (en fracciones que se acumulan: `declivePendiente`) y quita 0/1/2 puntos a lo que deja cada
  nocaut o sumisión con lesión (nunca menos de uno).
- **Tratamientos** (sustituyen a la lista vieja; el psicólogo ya tenía sus sesiones): cuello y mandíbula (+3 de
  barbilla máxima, 120.000, 24 días de baja), reconstrucción física (+2 de cardio y pegada máximos, 150.000, 30
  días) y campaña de imagen (+6 de carisma, 25.000). Cada vez ×1,8; dos veces por carrera los físicos y cuatro la
  imagen. No con una pelea firmada que no dé tiempo.
- **Presupuesto del campamento** de cada pelea: profesional 10% de la bolsa (mínimo 250), élite 20% (800), sin
  reparar en gastos 35% (2.500). Se paga al elegirlo, solo se sube y rinde con 12 días de campamento: +2/+3,5/+5%
  de forma la noche de la pelea; el de élite quita la mitad del castigo por estar estudiado y un cuarto del de
  llegar cargado; el total, todo el estudio y la mitad de la llegada.

**Medido** (seis carreras de cada, mismo peleador, 20 años como mucho): sin gastar, retirada entre los 33 y los 38
(media 35,5) con 8-42 millones parados. Gastando (alto rendimiento desde los 300.000 y el mejor campamento que
cueste menos de un tercio del saldo), entre los 37 y los 41 (media 39,8), habiendo gastado 10-43 millones, la
mayor parte en campamentos. Con los primeros valores (freno del 60%, 3 puntos por nocaut, tres tratamientos)
nadie se retiraba por desgaste: se rebajaron. Test: `dinero_con_sentido_test` (14 casos).

### Récords realistas con los años (8 de diciembre de 2026)

Aviso del jugador: "la mayoría de peleadores tienen récord regular, incluso en la UFC; que echen y fichen
según nivel y récord, que haya invictos, prospectos y de todo, no solo 15-11". La base empieza bien (UFA:
mediana 14-4, 47% con un 80% de victorias o más, 6% invictos), pero cada liga gana la mitad de sus peleas y
con los años todo iba al 50%. Medido con `tool/sim/records_test.dart` (semilla 7, sin jugador):

| A los 20 años | Antes | Ahora |
|---|---|---|
| UFA, mediana | 11-7 | 12-4 |
| UFA, ≥80% / 65-80% / 50-65% / negativo | 7 / 35 / 58 / 0 % | 25 / 65 / 11 / 0 % |
| UFA, invictos | 1% | 4% |
| PFC, récord negativo | 41% | 7% |
| Shoto Pro, invictos / ≤1 derrota | 3 / 25 % | 8 / 30 % |
| AFL, invictos | 3% | 7% |
| Plantilla de la UFA | 608 | 553 |

Qué cambió, en `lib/world_sim.dart`:
- `colchonDeRecord`: los primeros combates se eligen (debutantes, gente de relleno): +18% de ganar en los
  cuatro primeros, +10% hasta el octavo, +4% hasta el duodécimo. De ahí salen los 8-0 y los 10-1.
- `probabilidadRetiro`: con seis peleas o más, quien gana menos del 40% deja el circuito con un 10% más cada
  año; menos del 50%, un 4%. Primero se probó con un 30% y un 15%: se retiraba un 14% más de gente
  (`relevo_test`: 5060 retirados en seis años, con tope en 4433) y las plantillas no se reponían.
- `cortaLaUfa`: más derrotas que victorias, tres seguidas fuera del top 5, dos seguidas sin clasificar, o
  menos del 60% fuera del top 15 viniendo de perder. Antes solo lo primero y tres seguidas.
- `cortaUnaGrande`: las ligas con nombre (de Shoto Pro a la PFC) dejan ir a quien tiene dos derrotas más que
  victorias o encadena tres fuera de su top 10, y nunca por debajo de la plantilla de la división (los
  pesados de la KSV se quedaban en 21 de 22, y RIZIN conservaba el 52% de su gente en cuatro años, con un
  mínimo del 55%). Algún 5-6 se queda, como en la PFL o la ONE. Las de abajo (AFL, WOW...) se quedan con todos.
- `recordParaFichar`: la UFA ficha con el doble de victorias que derrotas (10-5 sí, 15-11 no); las grandes,
  con un 60%. Y el récord suma al elegir (`atractivo`): un 12-1 antes que un 15-8 del mismo nivel.
- Los cortados de la UFA se reparten entre las grandes de debajo (prestigio 60 o más), no todos a la PFC:
  la llenaban de exUFA y subía casi cuatro puntos de nivel en veinte años (ahora unos tres, como la PFL real).
  `world_sim_test` separa bajar de nivel (menos de 3) y subir (menos de 4,5).

La UFA pierde unos cien peleadores de plantilla en veinte años: hay menos gente con récord para subir. Sigue por
encima del 80% de la de partida (`test/records_realistas_test.dart`).

## La Contender por méritos y el patrimonio (9 de diciembre de 2026)

### La Contender

El jugador: "algunos peleadores pone que son del Contender Series, eso no es así; los que pelean ahí, que sea
porque se lo merecen y entran o no, igual que nosotros; puedes hacer más de un Contender si el primero lo
pierdes y vuelves a tener una buena racha".

- **Nadie es de la Contender.** La base trae gente con la etiqueta `DWCS`; al montar el mundo (también al
  cargar una partida de antes) `sacarDeLaContender` lleva a cada uno a la liga de cantera de su peso cuyo nivel
  mejor le cuadra, y las plazas `DWC|peso` desaparecen de los objetivos. La base no se toca.
- **Se entra por méritos, con la misma regla que el jugador** (`meritoParaLaContender`): dos victorias
  seguidas, cinco en la carrera, tres derrotas como mucho, 31 años o menos, sin cinturón, nunca en la UFA y
  desde una liga con nombre por debajo de las grandes (prestigio 12 a 74). Sin historial (la base, el primer
  año), dos derrotas como mucho.
- **Cada año, en el cierre del mundo** (`temporadaDeLaContender`, paso 4·C de `simularAno`): en cada peso con
  UFA, los ocho que más lo merecen, emparejados por nivel, cuatro noches de agosto a octubre. La pelea queda en
  los dos historiales con el nombre de la Contender. El ganador firma con la UFA si su liga aún puede soltarlo
  este año (el mismo tope que los fichajes); si no, gana pero se queda sin contrato, como en la de verdad.
- **El rival del jugador** sale de la misma lista (el de nivel más parecido), sigue en su liga y, si gana,
  firma con la UFA.
- **El jugador puede volver**: perderla ya no cierra la puerta (`_dwcsCompleted` ya no bloquea). Hace falta otra
  racha: de tres tras la primera derrota allí y de cuatro tras la segunda; con una derrota de margen más por
  cada Contender perdida. Quien la gana, o ya ha estado en la UFA, no vuelve.
- En el ranking, la Contender enseña cómo se entra, cómo lo llevas tú y sus últimas noches en tu peso
  (`Manager.contenderDelMundo`, guardado con el mundo).

Medido (`tool/sim/contender_y_ricos_test.dart`, diez años): 32 noches al año y 303 contratos de 320 (95%),
entre 135 y 163 fichajes de la UFA al año en total. Los ganadores vienen de muchas ligas (KSV 29, Road Fight Club 25,
Shoto Brasil 24, WOW 23, Combate Continental 22, Oktagen 17...). `plantillas_test` sigue en verde: con el ganador fuera del
tope de su liga, la KSV se quedaba en 21 de 22 en el pesado.

### El patrimonio

El jugador: "quiero que metas más usos para el dinero, más gastos, que el dinero realmente sirva; tira de
imaginación para que quieran ganar el máximo posible". Todo en `lib/patrimonio.dart` y la app Patrimonio del
móvil; cada gasto hace algo:

| Qué | Precio | Qué hace |
|---|---:|---|
| Piso en propiedad | 45.000 (+200/mes) | Coste de vida −30% (sin alquiler), +0,3 de fatiga por avance |
| Casa con jardín | 160.000 (+600/mes) | +0,6 de fatiga, −2 de tensión en casa al mes |
| Casa con gimnasio | 480.000 (+1.500/mes) | +0,9, −3 |
| Mansión | 1.600.000 (+4.500/mes) | +1,2, −4, +2 de carisma y 2.500 seguidores al mes |
| Sauna | 9.000 | +0,2 de fatiga por avance |
| Jaula y tatami | 35.000 | Entrenar mejora un 8% más a menudo |
| Cámara hiperbárica | 70.000 | Las bajas duran un tercio menos |
| La casa de tus padres | 90.000, una vez | Moral +25, tensión −20, reputación y seguidores |
| Viaje en pareja | 12.000, cada seis meses | Tensión −30, moral +10, fatiga −15 |
| Fondo para tus hijos | 30.000 por hijo | Tensión −10, moral +5 |
| Fundación | 10.000 / 50.000 / 250.000, una de cada al año | Reputación +1/+4/+12, seguidores y prensa |
| Documental | 25.000 / 150.000 / 600.000 | Seguidores y carisma; devuelve en doce meses del 60% al 170% según tus seguidores frente a los que pide |

La casa se vende al 85% (lo de dentro, al 50%); al mejorarla se paga la diferencia. La lista de los más ricos
del MMA pone tu patrimonio (dinero, casa a precio de venta, capital invertido) contra lo estimado de los
demás (`fortunaEstimada`: bolsas de su liga, más si es campeón o top 5, y sus seguidores). Entrar en el top
10 y llegar al uno dejan hito y noticia. Medido: el décimo tiene entre 1,2 y 1,7 millones y el primero, de
2,7 a 3 millones; un campeón de la UFA (pasa del millón) entra hacia el final de su carrera, y ser el primero
pide una carrera larga arriba.

Tests: `test/contender_test.dart` (seis nuevos), `test/patrimonio_test.dart` (ocho) y dos pantallas en
`test/pantallas_360_test.dart`.

### Las bolsas de las estrellas y los más ricos (diciembre de 2026)

El jugador: "los sueldos de UFC cuando eres una estrella son demasiado altos; Topuria cobrará 3-4 millones
por pelea, no mucho más; que no deje negociar tanto, que me deja subirle 2 millones del tirón. Los más ricos
tienen 2-3 millones y yo 1000 millones; ellos deben tener algo más, yo muchísimo menos, y que su patrimonio
vaya aumentando".

Lo real: Topuria, unos 3,5 millones con todo en la UFC 317 y 308 (unos 850.000 fijos); Makhachev, 200.000
fijos en la UFC 311 más el PPV; Peña, 1,39 millones en la UFC 316. Fortunas: McGregor unos 200 millones (con
sus negocios), Khabib unos 40, GSP o Lesnar unos 20.

Medido antes (`tool/sim/estrella_dinero_test.dart`, una estrella que pide el máximo en cada mesa): las subidas
por victoria (+15%), el contrato adelantado (x1,5), la cláusula de campeón (+10%) y la mesa (techo al doble
de la oferta) se multiplicaban sin techo, y el x2,5 del campeón iba encima. Un campeón cobraba 15, 300 y hasta
miles de millones por pelea; patrimonio a los doce años: de 300 a 500.000 millones. Los NPC, de 2 a 3.

Ahora:
- **Techo por pelea** (`Manager.techoDeEstrella`): 3,2 millones en la UFA (bolsa y bonus, con el extra de
  campeón, la revancha y la otra categoría); la superpelea, un 40% más. Las demás, sobre su techo de
  renovación de siempre (`techoDeBolsa`) por 2,5 (campeón) y un 25% de margen: la PFC queda en un millón y
  ONI en 875.000, y la economía de abajo no cambia. El PPV y los bonos de la noche van aparte (hasta unos
  480.000 de PPV).
- **Techo del contrato** (`techoDeContrato`): el de la pelea entre 2,5 (el x2,5 del campeón se suma al
  programar): 1,28 millones en la UFA. Lo vigila `_bolsaAlTecho` tras cada subida.
- **La mesa, menos flexible**: el techo de lo que se puede sacar sobre la oferta pasa del x2 al x1,35 en la
  UFA (x1,3 en las demás, x1,2 en las regionales) y nunca pasa del techo del contrato; el margen de la bolsa
  y el bonus con toda la palanca, del +60/80% al +35/45%; la prima por firmar y la escalada, también menos.
- **Impuestos y equipo de una noche grande** (`impuestoDeEstrella`): nada hasta 150.000, un 30% hasta el
  millón y un 40% por encima. Lo de abajo no cambia.
- **Los demás** (`fortunaEstimada`): las últimas peleas (doce como mucho) a la bolsa de su puesto, con las de
  campeón guardadas aunque pierda el cinturón (`titleWins` y el historial); las de antes a la base de su liga;
  el 40% se queda; las marcas según el carisma (de 85 a 99: hasta cuatro veces más); un 4% al año desde los
  27. Los retirados siguen en la lista con lo que tenían al irse (`LeyendaRetirada.fortuna`, se guarda),
  que les rinde un 3% al año; las veinte leyendas más ricas no se borran con el tope de 300.

Medido después: un campeón cobra 3,2 millones por pelea (4,5 en una superpelea) y su contrato llega a 1,28.
Una estrella dominante acaba la década con 20-50 millones, y llega a la cabeza de la lista hacia el noveno
o décimo año. La lista: el décimo con unos 14 millones y el primero con 27 al empezar; 31-34 a los cinco y
diez años; unos 35 a los veinte.

### Los treinta españoles del jugador y sus prospectos (diciembre de 2026)

El jugador mandó treinta españoles con su récord y gimnasio, y marcó seis grandes prospectos (Hervías, Pepe
Torres, Manuel del Valle, Miguel Navarro, Diego Esteche, Daniel Richardson) y dos buenos (Antonio Fofirca, Theo
Bashford): "los grandes prospectos son buenos y quiero que lleguen a la UFC casi siempre, aunque luego se
desarrollen más o menos según la partida; como mínimo nivel de top 15, y luego dependerá de sus victorias.
Los buenos, buenos pero no tanto".

Fuentes: las fichas de next-fight.com (récord, peso, gimnasio y última pelea) y combatreg.com para Gabriel
Gómez (2-0 en gallo en Inglaterra: Lilius Barnatt es un gimnasio inglés). Donde la lista del jugador trae un
récord más alto, manda la lista. Combat-edge pide comprobación de navegador: no se rodea. Lo aplica
`tool/ligero/espanoles_diciembre.py` (se puede repetir):
- Estaban 29 de 30; entra Gabriel Gómez (AFL, gallo).
- Miguel Navarro pasa a ligero y a WOW (pelea en WOW 35); Jonathan García a la AFL (AFL 46); David Mora a la PFC
  (dos peleas en la PFL en 2026). Récords al día: Hervías 4-0, Pepe Torres 12-1, Oriol Arenas 6-0, Diego Esteche
  2-0, Jonathan García 7-2, Enrique Expósito 5-2, Josep Florido 3-0.
- Hervías no tiene cinturón profesional (sus títulos de WOW son del campeonato de España amateur): #1 del medio
  de WOW, sin campeón.
- El wélter de Cage Warlords, vacante: Justin Burlinson ganó el título en abril de 2025 y en diciembre de 2026
  ya pelea en medio (11-2). Del Valle #1 y Callum Bellamy #2 (no hay rival anunciado; Ross Houston no pelea
  desde 2020). `Manager.kTituloVacanteDeSalida`: se anuncia en mayo del primer año y se pelea en junio; hasta
  entonces nadie hereda el cinturón sin pelear.
- Dudas que quedan: Óscar Márquez (la lista dice 2-0 en The Fighters Club Sur; la base, 3-0 en ligero de la
  AFL; la ficha de next-fight, 4-0 y debut en ONE, puede ser otro) y Javier Cabrera (3-0 en la lista; ya va 3-1
  tras perder en ONE Friday Fights 175, como está en la base).

Los prospectos (`kProspectosFijos`, en fighter_database.dart): el techo no sale de la tirada. El listón es el
15.º mejor nivel de la UFA en su peso, con ranking o sin él (con el último del ranking se quedaban en media
tabla); el gran prospecto, de dos a cinco puntos por encima; el bueno, uno o dos por debajo. Talento alto, y
crecen al ritmo de un joven hasta los 33 (el mundo corta a los 31 y los de 29-31 no llegaban). Los de 29-31
salen ya cerca del listón (Pepe Torres 85,5; Del Valle 81,6; Hervías 81,3), los jóvenes más abajo.

Medido (`tool/sim/prospectos_espanoles_test.dart`, seis mundos de ocho años): llegan a la UFA en 4-6 de 6
(casi siempre en el primer o segundo año); entran en el top 15 Hervías 5/6, Del Valle 6/6, Navarro 6/6,
Pepe Torres 3/6, Fofirca 5/6, Richardson 1-3/6, Bashford 0/6 y Esteche 0/6 (en el mosca ficha verde y le
cortan a la PFC). Antes del cambio: tres de ocho llegaban a la UFA y ninguno al top 15.

## Mi perfil, invitar y comparar (18 de diciembre de 2026)

La cuenta del móvil (`lib/cuenta.dart`), aparte de las partidas: `SharedPreferences` `mma_cuenta_v1`; si no se
puede leer se aparta a `mma_cuenta_v1_ilegible` y se empieza otra. Borrar una partida no la toca.

- **Una foto por carrera** (`FotoDeCarrera`), por `Manager.idDeCarrera` (nuevo; las partidas de antes lo reciben
  al guardarse y su foto de ranura `ranura:<r>:<nombre>` se adopta). Se pone al día en cada `SaveGame.save` y al
  retirarse. Tres partes que se juntan por separado (peleador, entrenador, negocio): hacerse entrenador no borra
  lo que se hizo peleando. La última foto sustituye a la anterior (no el máximo), para respetar la segunda
  oportunidad. La primera vez se siembra del salón de la fama (`salon:<nombre>:<récord>:<edad>`) y de las tres
  ranuras, sin contar dos veces la misma carrera. Ojo: las carreras de pupilos del salón (entrenando) cuentan
  como carreras al sembrar.
- **Logros de cuenta** (`kLogrosDeCuenta`, 67 en ocho grupos): de varias carreras (juega 10 carreras, 100
  victorias en total, cinturón en tres promotoras...) y de una sola (retírate invicto...). Nivel por XP
  (`xpParaNivel(n) = 50·(n−1)·n`, tope 99). Títulos y marcos se ganan con logros o nivel.
- **Racha de días**: un día sin jugar se perdona una vez por semana; si el reloj va hacia atrás, no cuenta.
- **Ventajas de salida**: +$5.000 y +1.000 seguidores al crear un peleador (solo peleador, una por carrera, se
  puede no usar). Salen de canjear un código, de cada amigo invitado (hasta diez), de algunos logros y de los
  niveles 10, 25 y 50. Disponibles = concedidas − usadas.
- **Invitar**: código de 6 letras y una de control (alfabeto sin 0/O/1/I), enlace a Google Play con
  `referrer=inv%3DCODIGO` y QR. Canjear: una vez; no vale el tuyo ni el de quien canjeó el tuyo.
- **Comparar**: el perfil público en `BSM1.<json base64url>.<suma FNV-1a>` (sin datos personales: alias,
  nivel, título, marco y cifras), por QR con la cámara (`mobile_scanner`, ML Kit sin empaquetar:
  `android/gradle.properties`) o pegado. Un amigo cuenta como invitado cuando os comparáis y su perfil dice que
  canjeó tu código.

Lo que no se puede sin servidor: comprobar de verdad que un invitado es otra persona (dos móviles del mismo
jugador valen), aplicar el código solo al instalar (Play Install Referrer: el `referrer` del enlace ya va
preparado), ni abrir el juego desde el enlace (App Links con `assetlinks.json` en un dominio propio; Firebase
Dynamic Links ya no existe). El enlace a Google Play no funciona hasta que el juego esté publicado. Para la
ficha de Datos: la cámara solo lee el QR en el móvil; no se guarda ni se envía nada.

## Realismo, fase 1: red de seguridad, cinturones y configuración (22 de diciembre de 2026)

Primera fase de `PLAN_REALISMO.md`. El control de requisitos va en `SEGUIMIENTO_REALISMO.md`.

- **Los cinturones de los otros pesos se perdían.** Entre peleadores del mundo solo se peleaba por el título en el
  peso del jugador, y nadie heredaba un cinturón vacante: a los 20 años quedaban 31 campeones en su peso y 1 entre los
  otros siete. `lib/cinturones.dart` (reglas) y `Manager._mesDeLosCinturones` (una vez al mes, peleando y en los
  negocios): el campeón defiende algo más de una vez al año y el vacante lo pelean los dos mejores que estén listos.
  No pelean por su cuenta tu rival, tu gente ni los de una oferta sin contestar; un cinturón tuyo de otro peso y el
  vacante de salida de la CWL no se tocan. Noticia, solo en la UFA; los reinados se apuntan en todas.
- **`getChampion` de otro peso** apuntaba en su registro al campeón del tuyo. Corregido.
- **Dos peleas en el mismo mes.** El cierre de año y la Contender elegían mes sin mirar el historial: 146 casos en
  70.000 peleas. `mesesLibres` busca el hueco más lejano de las demás: ahora, ninguno.
- **Campeones llamados «Novato 180».** `generarNombre` agotaba los cruces de nombre y apellido hacia el año 15. Antes
  de rendirse prueba con dos apellidos.
- **El final de la pelea se leía antes del vídeo.** Mientras se preparaba, el marcador ya decía «COMBATE TERMINADO» y
  un toque podía saltárselo. `_marcadorAhora` se congela también con `_viendoMomento`.
- **Ventajas de cada estilo**, en la creación, y el «contra» del resultado: salían en español en los otros idiomas.
- **Azar con semilla** (`lib/azar.dart`): todo el juego pide el azar con `nuevoAzar()`; `sembrarAzar(n)` hace que una
  prueba o una simulación salga siempre igual. `test/azar_test.dart` no deja usar `Random()` a secas en `lib/`.
- **Configuración de realismo** (`lib/realismo_config.dart`), sin pantalla: 24 sistemas, cada uno con activo,
  profundidad, gestión y avisos, y una sola pregunta para todos (`modoDe`). Hoy obedecen tres (`kEnUso`): el mercado de
  promotoras, los eventos y los escándalos. `OpcionesDePartida` lee y escribe ahí; lesiones, economía y carrera larga
  son dificultad y no las toca ningún perfil.
- **Partida, versión 9:** los reinados van en lista (los de antes, en mapa, se siguen leyendo) y las opciones llevan la
  configuración. `test/partidas_antiguas_test.dart` abre seis partidas de verdad de la versión 8.
- **Mirar el ranking te bajaba un puesto.** Al cargar, la plantilla se monta sin ti y los de detrás cierran tu hueco:
  empatabais en el puesto y ganaba la calidad. En `_normalizeRoster`, a igual puesto vas tú delante.
- **Enero era el mes 13.** `advanceWeek` corre lo de cada mes antes de cambiar de año: las promotoras quebradas no
  volvían nunca, el dinero de los fondos no se acababa y había noticias del «13/2028». `_mesReal` y `_anoReal`; `Noticia`
  corrige su fecha. Quien escriba algo en el cierre de mes, con esas dos.
- **Rival repetido.** La oferta en el peso de al lado (un 8 %) no miraba tus tres últimos rivales.
- **Montar el mundo, de 0,37 s a 0,04 s:** el país por el apellido recorría todas las listas por cada peleador; ahora hay
  un índice (`_culturasDeApellido`), con los mismos resultados. `contract_renewal_test`, que pasaba de los 20 minutos,
  también lo nota.
- **Kickboxers:** seis nombres inventados se parecían demasiado a peleadores reales. Cambiados; se guardan por número,
  así que una pelea firmada no se pierde.

**Medido** (`tool/sim/mundo_largo_test.dart`, semilla 1; este ordenador, modo de pruebas):

| Año | Avance (mediana / el peor) | Guardar | Partida / mundo | Gente | Divisiones con campeón | UFA |
|---|---|---|---|---|---|---|
| 0 | — | 178 ms | 6 / 462 KB | 11.668 | 260 de 262 | 8 de 8 |
| 1 | 4,9 / 450 ms | 172 ms | 175 / 891 KB | 14.501 | 255 de 282 | 8 de 8 |
| 5 | 5,0 / 187 ms | 184 ms | 248 / 1.369 KB | 14.639 | 240 de 282 | 7 de 8 |
| 10 | 5,8 / 270 ms | 178 ms | 305 / 1.370 KB | 14.919 | 258 de 274 | 7 de 8 |
| 15 | 5,2 / 227 ms | 173 ms | 339 / 1.362 KB | 14.706 | 251 de 274 | 8 de 8 |
| 20 | 5,2 / 196 ms | 189 ms | 372 / 1.326 KB | 14.595 | 255 de 274 | 8 de 8 |

Se mide justo al cerrar el año, cuando se acaban de retirar los campeones: es el peor momento. Un vacante dura como
mucho seis o siete meses (`kVacanteComoMucho`; con solo un 35 % al mes, a alguno le tocaban trece).

Comprobado: batería completa (1.526 pruebas; 48 de siempre se omiten sin sus variables) y, en el emulador, una partida
de la versión 8 con su pelea entera, cerrar y reabrir, y una carrera nueva con las opciones avanzadas cambiadas.

Coste frente al código anterior, los dos seguidos en la misma máquina (10 años): 4,8 → 4,9 ms por avance; el cierre de
año, igual (~200 ms).

---

## Realismo, fase 2: identidad, memoria, relaciones e historias (22 de diciembre de 2026)

- **Cada persona, un número** (`lib/persona.dart`) que no cambia al renombrarla ni al poner un paquete de nombres.
  Gimnasios, técnicos, agentes y esquinas se guardan por clave (`lib/catalogo.dart`), no por su puesto en la lista.
  Partida, versión 10.
- **El archivo de hechos** (`lib/archivo.dart`, `lib/memoria.dart`): peleas, títulos, retiradas, fichajes, gente que
  entra y sale de tu equipo... con fecha, protagonistas y causa. Lo pequeño se olvida (a los 5 o 10 años); lo tuyo y lo
  que explica otra cosa, nunca. Va aparte de la partida: si se estropea, la partida se abre igual.
- **Carácter, metas y relaciones** (`lib/caracter.dart`, `lib/relaciones.dart`): salen de la persona y de lo vivido, no
  se guardan. Donde ya había una cifra (lealtad del equipo, calor de una rivalidad), manda ella.
- **Historias** (`lib/historias.dart`): el reencuentro con un antiguo rival o con quien trabajó contigo; el otro
  responde semanas después según cómo es y lo que le hiciste, con cinco finales. Con la pelea firmada nadie propone
  entrenar juntos, y si peleáis antes de que conteste, la jaula lo cierra.
- **Diez historias más** (`lib/historias_escenas.dart`), cada una con lo que hiciste y lo que pasó de verdad después: el
  compañero gana o pierde su siguiente pelea, el préstamo vuelve o no, pedir la revancha pone ese rival en la mesa.
- **Ir de sparring cuesta** (`lib/de_sparring.dart`): ocho días en el campamento de otro sin entrenar lo tuyo. En 160
  sesiones con fatiga 20, a tope: 61 puntos y 5 lesiones; con cabeza: 31 puntos y 2.
- **Un solo reloj:** el mes del mundo y el de lo que tienes son los mismos entrenando y en los negocios.

**Fallos de antes que han salido al hacerlo, corregidos:**
- Al poner un paquete de nombres, media partida seguía con los viejos.
- Cambiarte el nombre borraba la gráfica de evolución.
- Los nombres de los retirados se reutilizaban (1.265 en 15 años): dos personas distintas parecían la misma.
- Un suceso que llegaba con otro sin contestar lo borraba. Ahora espera su turno, y caduca si ya no viene a cuento.
- Con un paquete de nombres, a quien había creado el juego con el mismo nombre que alguien de la base le cambiaba el
  nombre al volver a entrar (10 personas en dos mundos de cinco años). Un paquete solo habla de la gente de la base.
- Los puntos de golpeo, lucha, sumisiones, defensa y visión que daba un suceso se borraban en el siguiente entrenamiento.
  Ahora van a una habilidad concreta y se quedan, tres al año como mucho. Nivel tras diez años (seis carreras que deciden
  al azar): 85,8 antes; 88,7 ahora; sin el tope eran 94,4.
- Al retirarte se paraban el mercado de promotoras, los vídeos, tus inversiones y los derechos del documental.

**Medido** (`tool/sim/mundo_largo_test.dart`, 30 años, semilla 1; este ordenador, modo de pruebas):

| Año | Partida + mundo antes | Ahora, con el archivo | Del archivo | Hechos |
|---|---|---|---|---|
| 1 | 1.066 KB | 1.144 KB | 33 KB | 939 |
| 10 | 1.675 KB | 1.893 KB | 192 KB | 6.271 |
| 20 | 1.698 KB | 2.047 KB | 293 KB | 9.248 |
| 30 | 1.773 KB | 2.193 KB (+23,7 %) | 367 KB | 11.708 |

Cada cuánto salen (`tool/sim/historias_sim_test.dart`, 4 carreras de 12 años): 2,8 historias al año, antes 1,2, y todos
los sucesos juntos 24,6 al año, antes 24,0. El reencuentro baja de 56 a 18 en 48 años y deja sitio a las demás. La
charla ante las cámaras no salió ninguna vez: pide una rivalidad con calor, y quien decide al azar no las calienta.

El tope era un 25 %. Para no pasarse, los títulos de las ligas pequeñas y los fichajes menores se olvidan (el reinado
queda siempre en la historia de su cinturón) y el archivo no lleva copia. El avance sigue en 5-8 ms; guardar, de unos
250 a unos 330 ms al año 30.

## Realismo, fase 3: a los tuyos les hacen ofertas (22-12-2026)

Quien te entrena es una persona (`lib/tecnico.dart`): de dónde viene, lo que lleva encima, cómo habla, lo que enseña y lo
que suena, que no van juntos. A él y a cualquiera de tu equipo (staff, técnicos de tu gimnasio, esquina) se lo pueden
querer llevar por una causa de verdad, y se habla frase a frase. Subirle el sueldo ayuda, pero a veces se va igual.

- **Mil historias** (`test/tecnicos_mil_historias_test.dart`): 966 distintas, los 16 motivos, los 11 finales y 19 giros;
  con una subida sobre la mesa se van igual 132 de 284.
- **Cada cuánto** (`tool/sim/tecnicos_sim_test.dart`, 48 años): una cada 2,2-2,7 años. El motivo que ya salió pesa mucho
  menos la vez siguiente.
- **Los sueldos, una sola cifra:** cada uno cobra lo suyo y se lee en un único sitio. Antes, el Banco, el selector de
  staff y el coste del gimnasio enseñaban el sueldo sin la subida, y el Banco no contaba ni médicos ni ayudantes.
- **La esquina no cobraba:** su precio por pelea se enseñaba, pero no se descontaba. Ahora sí, en cada pelea.
- **Fallo de la memoria corregido:** la clave `entrenador.1` se leía como la persona número 1 (tú).

**Más rápido:** en cada avance se montaba el mundo entero de los vídeos para un tuit y todos los rankings antes de sortear
si había pelea. Un año de entrenamiento gastaba en eso unos 180 de 480 ms (modo de pruebas).

## Realismo, fase 4: tu vida y lo que decides (22-12-2026)

Los tuyos son personas (`lib/cercanos.dart`), el mes tiene catorce tardes (`lib/tu_tiempo.dart`), cada uno te mira a su
manera (`lib/reputaciones.dart`) y hay dieciséis historias de casa (`lib/historias_de_casa.dart`), de dos a tres etapas.

- **Cada cuánto** (`tool/sim/historias_sim_test.dart`, 2 carreras de 10 años): 4,2 historias al año (eran 2,8) y 26,1
  sucesos en total (eran 24,6). Nivel a los 32 años, 88,3 de media; en la fase 2 eran 88,7.
- **Decidir lo contrario** (`test/vidas_distintas_test.dart`): dos carreras de seis años con la misma semilla y las
  respuestas opuestas acaban con otra manera de ser. Ninguna historia se repite antes de su enfriamiento.
- **Quien te vende a la prensa** tenía de qué: con alguien muy cercano pasa mucho menos que con quien quedó resentido, y
  ni ese lo hace siempre. Preguntar antes de romper sirve de algo.
- **El reparto de tardes de siempre no da ni quita**: solo mueve lo cerca que estáis. En campamento queda siempre una
  tarde suelta para ir a ver a alguien.
- **Los negocios no enseñaban los sucesos**: `despues_screen.dart` no miraba `pendingEvent`. Ahora salen al pasar el mes.

### Las decisiones que te hacen mejor o peor (22-12-2026)

54 más (`lib/historias_del_oficio.dart`, `lib/historias_del_camino.dart`) y las nueve de las montañas: 80 en total con las
de antes. Mueven el techo y el ritmo de mejora, y lo que dejan lo respeta toda la partida (`lib/consecuencias.dart`).

- **Repaso de las 80, una a una.** Las cuentas y la gente ya cumplían; fallaban los tiempos y las ausencias. Ahora un
  rodaje, una mudanza o un luto son días sin entrenar y retrasan la pelea; quien se lesiona falta y vuelve; una residencia
  o un cuidador se pagan cada mes, hasta el final; si te mudas, el gimnasio de antes queda lejos.
- **Cada cuánto** (6 carreras de 10 años): 6,3-6,6 historias al año (eran 4,2) y 28-30 sucesos en total (eran 26,1). En una
  carrera casi ninguna se repite.
- **No regalan nivel:** a los 32 años, 86,8-89,2 (antes, 88,3). El techo acaba entre 1 punto menos y 5 más.
- **El ritmo se nota:** en 1.500 sesiones iguales, 2.067 puntos a buen ritmo, 1.784 normal y 1.527 estancado.

### Las 50 del dueño: decisiones de carrera (23-12-2026)

41 historias nuevas y nueve que ya estaban y ganan una tercera opción (`lib/historias_de_la_carrera*.dart`).

- **Todas se cumplen, comprobado frase a frase.** `loQueNoSeCumple` lee lo que dice cada respuesta y mira la partida:
  si se jubila, la esquina está vacía y no vuelve; si es un año fuera, no entrenas en casa ni ves a los tuyos; si es una
  sola marca, no llegan otras. Unas veinte frases iban más lejos que la partida y se corrigieron.
- **Cada una en su situación.** Las que piden un momento raro no salían casi nunca: ahora van delante cuando toca. En
  nueve carreras de 16 años, el título con la rodilla rota sale siete veces; antes, ninguna en seis de diez.
- **Cada cuánto:** 6,1-6,8 historias al año y 28-30 sucesos, como antes de meterlas.
- **No regalan nivel:** a los 35 años, 90-92 el peleador bueno, 83-87 el mediano y 80 el modesto.
- **Vidas distintas:** eligiendo siempre lo primero, dos títulos y cariño normal; siempre lo segundo, uno o ninguno y
  casi nadie que pregunte por ti (`OPCION=0` y `OPCION=1` en `tool/sim/historias_sim_test.dart`).

## Realismo, fases 5 a 7M: el mundo por dentro (23-12-2026)

- **Fase 5.** Gimnasios, oficinas de representantes y promotoras tienen dueño, cuentas, gente y pasado, y abren o cierran por
  algo que queda en el archivo. La afición va aparte de los seguidores. Apagado cada sistema, la partida sigue como iba.
- **Fase 6.** El descubierto ya no se perdona: se debe, con cuotas y salida. 30 decisiones de oficio, con nueve meses como
  poco entre dos del mismo (`tool/sim/oficios_sim_test.dart`; con 20 se gastaban en año y medio).
- **Fase 7.** Una ficha por cinturón y los Eternos, el muro del mundo, que empieza vacío y se llena votando.
- **Fase 7M.** Catorce deportes, 55 organizaciones inventadas y unos 2.000 deportistas; 429 son los mejores de cada
  deporte con el nombre retocado. Récord por deporte y el de MMA intacto.

## Realismo, fase 8: lo que tarda (23-12-2026)

Con el juego compilado (`tool/sim/compilado.dart`, en Windows; en un móvil, sin medir):

| | Campeón, 10 años | Entrenador, 30 | Promotor, 40 |
|---|---|---|---|
| Un día | 1,1 ms | 0,9 ms | - |
| Un mes | 8,8 ms | 7,1 ms | 4,9 ms |
| Cierre de año (el peor) | 92 ms (136) | 137 ms (217) | 95 ms (205) |
| Guardarlo todo | 59 ms | 54 ms | 60 ms |
| Ocupa | 1,1 MB | 1,4 MB | 1,2 MB |
| Hechos en el archivo | 2.989 | 5.486 | 5.703 |

Abrir la partida, 11-46 ms, y 150 MB de memoria. Por eso sigue en `shared_preferences`: mudarla de sitio arriesgaba
partidas para ahorrar unas centésimas.

## Realismo, fase 9: cuarenta años (23-12-2026)

`tool/sim/decadas_test.dart`, en los cinco modos y siete partidas.

| Entre los años 20 y 40 | |
|---|---|
| Peleadores en el mundo | 2.147-2.208, con una edad mediana de 28-29 y ningún nombre repetido |
| En ligas de debut / en las grandes | 1.200 de 1.206 / 940-983 de 1.025 |
| Cinturones con campeón | 67-73 de 74 |
| Nivel medio | UFA 81,8-84,4 (empieza en 86-87); PFC 77-79; ONI 75-76; AFL 59-60 |
| Promotoras y gimnasios abiertos | 33-38 de 38; unos 30, con hasta 9 cerrados |
| Lo más que se está sin pelear | 132-256 días |
| Archivo | 5.800-6.900 hechos |

- **El mundo se encogía** de 2.180 a unos 1.740 peleadores: al cerrar o crecer una liga de debut, sus plazas pasaban a las
  grandes y dejaba de entrar gente. Ahora se quedan en su escalón (`esLigaDeEntrada`).
- **La promotora llevada por su equipo cerraba** a los 18-23 meses, porque nadie renovaba ni fichaba. Ahora lo hace
  `_elEquipoCuidaLaPlantilla`: las cuatro partidas de prueba siguen en pie a los nueve años.
- **Se puede perder una fortuna:** una carrera pasó de 10 M a casi nada comentando peleas, por el tren de vida. Es lo
  buscado: el banco avisa y se puede bajar.

## Realismo, fase 10: ningún perfil da ventaja (23-12-2026)

`tool/sim/perfiles_test.dart`, cuatro años con seis semillas por perfil:

| | Rápida | Equilibrada | Avanzada | Hiperrealista |
|---|---|---|---|---|
| Nivel ganado | +6,7 | +7,1 | +7,0 | +7,0 |
| Decisiones al año | 14,9 | 29,8 | 34,0 | 33,9 |

La fatiga queda entre 37,5 y 38,3 en los cuatro, y el dinero, dentro de lo que varía entre semillas.

## Lo que quiere cada uno (23-12-2026)

Las 17 metas ya mueven algo (`lib/metas_de_la_gente.dart`): una cosa cada tres meses como mucho. De las cuatro decisiones
que salen de ahí, cada una aparece de 2 a 9 veces en doce carreras de doce años; el total sigue en 6,0-6,4
historias al año. Con la primera versión, tres no salían nunca (en 190 años) y con la segunda, una salía en todas.

## Decisiones con tu nombre, idas y vueltas (23-12-2026)

`tool/sim/historias_sim_test.dart`, seis carreras de once años: 6,0-6,7 historias al año, como antes. De las ocho de
`lib/historias_con_nombre.dart`, la carta sale siempre (y vuelve a los cuatro años o más); las otras seis, en más o menos la
mitad de las carreras, porque cada una trae las suyas (`Manager.esDeEstaCarrera`). Sin ese reparto, el mote y el compañero
que cambia de peso salían en todas.

En doce años del mundo, 75 cambios de peso y 14 regresos (`lib/idas_y_vueltas.dart`), sin mover el nivel de las grandes.

## El universo de los deportes y sus reglas de verdad (23-12-2026)

21 deportes y 158 organizaciones, con cinturones y campeonatos nacionales, continentales y mundiales; se vive de cualquiera desde
la pantalla principal. Cada deporte se ha repasado con el reglamento de su federación: la tabla y las fuentes, en `PLAN_UNIVERSO.md`.

- **Cómo se decide un combate de judo:** el 41 % por ippon y cerca del 10 % en la técnica de oro. Antes llegaban demasiados.
- **Lethwei sin jueces:** cerca de la mitad acaban en empate, como pide la regla de siempre: si los dos siguen de pie, nadie gana.
- **Carreras de diez años en nueve deportes** (`tool/sim/vivir_sim_test.dart`): se llega a lo nacional, a lo internacional y al mundial
  según lo que valgas, y nadie se queda parado.
- **Fallos que salieron al repasar:** la nacionalidad elegida al crear no se aplicaba; te invitaban a una gala de tu ciudad estando medio
  año en las montañas; al completar una liga con poca gente, alguien podía llamarse como un campeón de otro deporte.

**Las frases de cada deporte** (`tool/bancos/deportes/`): 528 grupos y unas 1.230 frases, en tres idiomas. Repetición dentro de un mismo
combate, en sesenta simulados por deporte: del 1 al 6 % en los de tapiz y del 4 al 10 % en los de ring. Los faltos de frases propias
decían cosas de la jaula; ahora `test/voz_de_deporte_test.dart` falla si una palabra es de otro deporte.

## Fluidez y fotos (23-12-2026)

Medido con el juego compilado (Windows, versión de medida): `tool/sim/fluidez.dart` lo recorre solo y `tool/sim/compilado.dart` mide
la lógica con un campeón de diez años.

| | Antes | Ahora |
|---|---|---|
| Pasar un día (mediana, `campeon`) | 0,9 ms | 0,3 ms |
| Cambiar de año (mediana, `campeon`) | 166 ms | 63 ms |
| Peor fotograma al abrir el móvil | 197 ms | 8 ms |
| Peor fotograma al abrir una app del móvil | 164 ms | 11 ms |
| Deslizar cualquier pantalla (95 %) | 1-2 ms, y 33 en Tubo | 1-3 ms |

Parte de lo de «antes» era la primera vez que Windows prepara cada efecto, que en un móvil no se nota: ahora se mide tras una vuelta de
calentamiento. Lo que sí cambia en el móvil:

- **Las transiciones** esperan a que la pantalla nueva esté pintada (`lib/theme/sin_tiron.dart`). Antes el primer fotograma se comía media
  animación y se veía a saltos. Y al cerrar el móvil, los ajustes o la tienda, la partida se guarda cuando la animación ha acabado.
- **El fondo del inicio y del móvil** ya no lleva desenfoques: el haz del foco es una malla de colores y las ascuas, discos.
- **El cambio de año** rehacía la lista de nombres cogidos por cada peleador nuevo; **el día**, la de las cuentas de Redes por cada tuit.
  Los sorteos son los mismos: la misma semilla da el mismo mundo.

**Las fotos**, miradas una a una. Fuera 120 de las generadas, por brazos de más, cuerpos fundidos, cuerdas de ring en un tapiz o letras parecidas a una marca.
Donde salían mal era siempre con dos cuerpos agarrados, así que las nuevas son de un solo deportista con la ropa de su deporte (`DE_UNO`
en `tool/imagenes/ia.py`). Lo descartado queda apuntado en `elegir.py` y `recortes.py`.

## Los que compiten hoy en los otros deportes (23-12-2026)

`tool/deportes/atletas.txt` trae una segunda tanda (`%% 2`) con la gente en activo de los 21 deportes, en todos los pesos, y dónde
compite cada uno (`gr.ufa*` si es su campeón, `+` para un segundo cinturón). `generar.py` la pasa a `lib/atletas_banco.dart` con el nombre
retocado; quien ya está en la base de MMA, o se llama como un retocado suyo, no entra dos veces.

- **De dónde salen:** rankings y campeones de boxeo, GLORY, ONE, Rajadamnern y BKFC; ADCC, IBJJF y UFC BJJ de 2026; mundiales de
  lucha y judo, Juegos Asiáticos y NCAA de 2026; sambo, WAKO, IFMA y wushu. Cotejados con un script: tres de cada cuatro nombres están
  en esas páginas; los demás son conocidos de su deporte puestos de memoria. **El nivel y, en muchos, el año de nacimiento son
  estimados.**
- **Ocho organizaciones nuevas:** UFA BJJ, ONI Grappling, BJJ Starz, Zufa Boxing, Premier Boxing Kings, Krash, Gromada y Top Dogs.
- **Partidas empezadas:** entran una sola vez al abrirla (`MundoDeDeportes.tanda`), quien siga en edad, y sin quitarle el cinturón a nadie.
- **Veladas en el tapiz** (`OrgDeporte.porVeladas`): UFA BJJ, ONI, BJJ Starz, Who Is First y Real Freestyle League van por combates, con un
  cinturón que se gana haciendo cola, se defiende y se pierde. Antes, cada noche era una superpelea suelta y el oro se rifaba entero.
- **Arreglado de paso:** el paquete de los nombres reales no se aplicaba a los atletas de los otros deportes (se ignoraban por no
  estar en la base de MMA), y la poda del mundo borraba a los extranjeros que no tenían un escalón de abajo donde caber.
- **Lo que pesa:** 314 KB al empezar y 491 a los diez años; sembrar, 0,1 s.
- **Quién te llama** (`_loTuyoTeLlama`): de lo de arriba se sorteaba entre las tres primeras ligas de la lista, así que las que se añaden al
  final no llamaban nunca. Ahora entran todas las de ese escalón, y la casa mundial donde acabas de ganar quiere que vuelvas (40 %).
  Medido con 16 carreras de catorce años esperando a que llamen: en grappling, de 13 a 44 de cada 100 combates son de nivel mundial;
  boxeo (21 a 26), kickboxing (46 a 41) y muay thai (32 a 28) se quedan como estaban. Campeones del mundo: 15, 12, 14 y 14 de 16.
- **El circuito nacional de grappling cuesta algo más** (63 a 65 de nivel medio): ahora lo llenan los españoles de verdad.
- **En las montañas** ya no te visita una leyenda «en el gimnasio» (lo cazó `fuera_de_casa_test`).

## Tu promotora y sus otras disciplinas (23-12-2026)

Medido con `tool/sim/casas_sim_test.dart` (cuatro carreras de seis años por promotora, de 74 a 89 de nivel, pidiendo algo cada mes):

| Lo que se pide | Lo que contestan |
|---|---|
| Una noche suelta | Que sí, algo más de la mitad; el resto, verte antes, ganar algo fuera o esperar |
| Las dos cosas, o un contrato aparte | La mitad de las veces, primero una noche; una de cada seis acaba en papel |
| Cambiarte | De 40, 17 con papel (6 de prueba, 7 cobrando menos y 4 enteros); 10, a ganar algo fuera |

- **Lo que cuesta ir a dos o tres cosas:** sin salir de la jaula, de 14 a 19 peleas de MMA en seis años; compaginando, de 8 a 13.
- **Dos fechas** hubo entre dos y catorce veces por carrera. Entre una noche a golpes y la siguiente tienen que pasar 36 días; tras una de tapiz, 10.

## Volver a una promotora, las compras y los creadores (23-12-2026)

- **Volver:** quien se va campeón sin perder el cinturón vuelve de aspirante número uno y su primera pelea es por él; quien se va clasificado,
  cerca de su puesto; si pasa mucho tiempo o pierde fuera, más abajo. En una partida de antes, sin el puesto apuntado, sale de sus peleas.
- **La Contender y el reality** ya no llaman a quien estuvo en la UFA ni a quien peleó en otra grande.
- **Peleadores del mundo:** un excampeón que vuelve entra sexto, no sin ranking.
- **Sin arreglar** (raro, sale de peleas prometidas en una historia): alguna pelea de un clasificado contra uno sin ranking.
- **Segunda oportunidad:** fallaba si la app se cerraba a mitad de pelea, y no existía en boxeo, kickboxing, los otros deportes ni los torneos.
- **Bolsa del campeón y objetivos** usaban la bolsa de la jaula aunque se viviera de otro deporte.
- **Creadores:** Gonzalo Campos es el periodista (el de antes, inventado, cambia de nombre en las partidas empezadas); entran Desde La Jaula y El Rookie.

## Todo más fluido para salir (23-12-2026)

Aviso del dueño probando la web: «va muy pillado, los botones tardan y las animaciones de los momentos van a tirones». Medido con
`tool/sim/fluidez.dart` en el emulador de Android (compilado, con gráfica) y en Chrome con el procesador frenado cuatro veces.

- **Los momentos (vídeo 2D):** cada fotograma eran unas mil órdenes (620 trazados, 58 recortes). Ahora son 109 trazados y unas 24 mallas:
  los trazos de músculo, sudor, polvo, gotas y confeti van juntos (`_Malla`), la cabeza es una imagen hecha una vez por gesto (`_cabezas`),
  y el público de delante y el emblema del pantalón, otras. Se ve igual. Pintar un fotograma, en Android: de 17-20 ms a unos 10.
- **3D aparcado** (`AppPrefs.hay3d`): 70 MB menos de juego.
- **Avanzar días**, en Android: la respuesta se construye en 4-10 ms y guardar la partida son 3-7. Lo único que se notaba era el cambio de
  mes, que guarda el mundo: ahora espera a que la pantalla esté quieta (`SaveGame.save(conCalma: true)`).
- **La web** no tiene segundo plano: comprimir el mundo y el archivo paraba el juego. Ahora comprime el propio navegador
  (`comprimirFuera`), y varias acciones seguidas se guardan una vez. Compilada con `--wasm` y con las cabeceras de `web/_headers`, los
  vídeos van cuatro veces mejor que con la compilación normal.
- **Pantallas y botones (24-12-2026):** las fotos que se desvanecen eran un `ShaderMask` cada una (una capa en cada fotograma): ahora, una
  malla (`FotoFundida`; comparada píxel a píxel con la de antes, 3 de 255 de diferencia como mucho). El fondo de noche se guarda como
  imagen, Mi perfil se construye por partes (`ColumnaPorPartes`), Logros solo construye las filas que se ven, y el cartel, el chat y las tramas
  de los canales van en un trazado. Los otros deportes de una partida de antes se siembran mientras carga.
- **Lo que se probó y se quitó:** convertir en imagen la pantalla que se mueve en una transición (`toImageSync`). Cada transición empezaba con un
  golpe de 30-65 ms y pintaba a 15 de media; pintándola de verdad, 3-5 de media y 5-10 de pico.
- **Cómo queda, en Android** (emulador, `cortas`/`pantallas`/`dias`, p95 en ms): deslizar, 1-3 de construir y 4-5 de pintar; volver de una
  app, 1-2 y 5-9; pasar un día, 3-8 y 4-7. Las medias de pintado de «16» de algunas filas son la espera a la pantalla del emulador, no trabajo:
  la misma fila sale a 3-5 en otra pasada.

## Más fácil de entender, familias de deportes y separarse de verdad (24-12-2026)

Petición del dueño: que se elija el deporte en general y dentro la modalidad, que el juego sea intuitivo sin quitar nada, más decisiones
difíciles y que separarse cueste según los papeles y los hijos.

- **Empezar:** con el nombre basta. Los puntos se reparten solos según el estilo y la primera carrera viene con consejos.
- **Primeros pasos** en el Inicio, uno cada vez, y para qué sirve cada app la primera vez que se abre. Las partidas de antes no lo ven.
- **El tutorial, por partes:** antes iban de dieciséis a dieciocho pasos seguidos el primer día; ahora seis, y cada pestaña y el móvil se
  explican al abrirlos. Nuevos: la primera oferta de pelea, negociar, quedarse sin contrato y la suspensión. Quien vio el de antes no
  repite nada (`mma_tutorial_por_partes`). Desde Ajustes, con la carrera en marcha, las pestañas y el móvil siguen yendo seguidos.
- **Recomendaciones:** qué conviene hoy (entrenar o descansar), «Que elija tu entrenador», qué es cada habilidad, qué hace cada táctica en
  el motor y las apps del móvil por grupos, con las del día a día en la primera página. «NR», «Unranked» y «Training camp», fuera.
- **Familias:** 21 deportes en nueve. En modalidades hermanas se puede tener fecha en dos a la vez.
- **Separarse:** en gananciales, la mitad de lo ganado desde la boda; si no llega, se vende la casa y el resto va a 36 plazos.
  Manutención por hijo menor: 14, 21 o 26 % de lo que se gana (la mitad en compartida), entre $200 y $9.000 por hijo.
- **Confianza de la pareja** (0-100, empieza en 60, aparte de la tensión): casarse en gananciales, +10; pedir separación de bienes, según
  quién sea: le parece normal (+3), firma dolida (-9 o -16) o dice que no (-20, sin boda, y si quedaba poca puede irse). Ya casados, -14
  si firma y -22 si no; hablándolo, +5. Mueve la tensión de cada mes y las rupturas. Por debajo de 35, separarse cuesta abogados (2 % de lo
  que tienes, de $1.500 a $25.000). Quien dejó el trabajo por la casa: $700 al mes, con tope de un cuarto de lo que tienes.
- **La vida, a su ritmo:** la siguiente etapa salía con un 6 % fijo al mes y se perdía si había pasado otra cosa. En ocho carreras de doce
  años nadie se casaba ni tenía hijos, así que separarse no costaba nunca nada. Ahora espera su turno y gana fuerza con los meses
  (`ganasDeSeguir`): doce de doce llegan a boda e hijos (boda entre el tercer y el octavo año). También entrenando y con tus negocios.
- **33 decisiones nuevas**, con todo lo que prometen comprobado en cada una de sus opciones.

## La última pasada de fluidez (24-12-2026)

- **En inglés y portugués, cada frase con datos costaba de 1,2 a 1,6 ms en un PC** (compilado; en un móvil, varias veces más): `traducir` recorría
  todas las plantillas con una expresión regular. No se había visto porque solo se medía en español, que no traduce nada. Ahora se
  buscan por un índice de cuatro letras y se casan a mano: 0,009 ms. Preparar el idioma, de 140-165 ms a 17, y a trozos con el menú ya en
  pantalla (`prepararTraduccion`). Comprobado contra la de antes: 416.362 frases, todas iguales.
- **Medir en los dos idiomas:** `solo.txt` admite `pantallas,en` o `dias,pt`.
- **Deportes**, de 35-39 ms a 6-7 al abrir (cada organización se calcula al llegar a ella; parte de lo de antes era de la medida, que no
  llenaba los deportes al cargar como hace el juego). **Logros**, de 22 a 6-8.
- **Las pestañas que se preparan solas** esperan si hay un dedo en la pantalla o algo moviéndose.
- **Cómo queda en Android** (emulador): ninguna pantalla pasa de 18 ms de construir al abrirse, en español ni en inglés, salvo abrir la
  partida (19-41), que va durante la carga. Pasar un día, 21 el peor. Deslizar, 1-3 ms.

## 36 decisiones que se pagan mucho después (24-12-2026)

Petición del dueño: más decisiones complicadas, de todo tipo, que pesen a corto y a largo plazo, y que lo que dicen pase siempre.

- **29 de entrada** (`lib/historias_a_la_larga.dart`): once de casa (el medio hermano, la casa del pueblo, el niño de acogida, el corazón de
  familia, tu madre con tu entrenador, el hijo que no oye, el padre que se fue...) y dieciocho del oficio (la puerta de la jaula que no
  cerraba, el brazo del chaval, el seguro, el curso, el incendio del rival, el luto, la libreta del ascensor, el adelanto, el tatuaje...).
- **7 que solo salen años después**, si decidiste aquello: el desmayo (20 meses o más), el médico de la cicatriz (84), tu doble del videojuego
  (30), la factura del hospital (3 y estando de baja), el vídeo siete (18), la marca de la espalda (24) y la plaza del pueblo (30).
- **Todo comprobado:** cada una se juega 54 veces por todos sus caminos y se compara lo que dice la frase con la partida (bajas, pagos al mes,
  peleas por cumplir, fechas que se mueven, quién entrena contigo, hijos, lesiones que se curan, trabajos que se pierden). También guardando
  y abriendo a medias, y perdiendo la promotora, el gimnasio, el equipo o a la persona.
- **El niño que se queda es tu hijo** (`Manager.adoptar`): cumple años y a los 18 puede querer pelear. Solo sin más hijos, porque van en el
  orden en que nacieron; mientras se decide lo suyo no llega un embarazo.
- **El seguro** se paga cada mes mientras peleas y se acaba al dejarlo.
- **Cada cuánto salen** (diez carreras de hasta catorce años): 7,1 historias al año; de las nuevas, 13 por carrera (127 en
  total) y ninguna más de una vez. De las que vuelven años después salieron 7 en las diez carreras. No salieron tres: la del representante
  enfermo (el simulador nunca lo tiene), el médico de la cicatriz y la marca de la espalda.

## Todo por partes: otra vuelta a la fluidez (24-12-2026)

Medido con el juego compilado: 87 pasos que no se habían medido (menú, creación, tienda, ajustes, vitrina, historia, gimnasios, promotoras,
representantes, afición, bolsillo, oficios, retirada, mesa, noche de pelea) y dos partidas largas, de nueve y de veintiocho años.

- **Las páginas largas abren con lo que se ve** (`ListaPorPartes`, `AlcancePorPartes`): construían además un trozo por debajo, y las de los
  negocios, 2.500 puntos. Ahora eso se prepara con la pantalla ya quieta, 160 puntos por fotograma, y deslizar encuentra más hecho.
- **En Android** (emulador, lo peor de construir, ms): Empresa, de 24,9 a 8,0; Fichar, de 16,5 a 4,8; pasar el mes en los negocios, de 15,8 a 8,6.
- **Tubo al deslizar** (PC, p95 de pintar): de 25,7 a 2,7 ms; las miniaturas se preparan de una en una y no varias a la vez.
- **El muro de los Eternos** con décadas de mundo (126 nombres): de 19 a 4,5 ms.
- **Abrir una partida:** poner al día el mundo (20-65 ms) se hacía en el primer fotograma del Inicio; ahora, durante la carga (`ponerAlDiaElMundo`).
- **La primera pelea:** el movimiento del vídeo que se calienta bajo el cartel se calculaba en el hilo de la pantalla; ahora, en otro.
  De 136 a 92 ms la primera vez de la sesión (lo que queda es cargar los dibujos) y de 15 a 8 las siguientes.
- **Tu aspecto, al crear:** la figura respira a 30 por segundo y no a 60: la mitad de trabajo para lo mismo.
- **Android a 90 o 120 Hz:** se pide la mayor velocidad que dé la pantalla (`MainActivity.aLaMayorVelocidad`); algunos móviles dejan las
  apps a 60. iOS ya lo tenía. Sin probar en un móvil de verdad: el emulador va a 60.
- **Trampa:** parones de pintado de 300-500 ms repartidos por cualquier pantalla. Son del PC: compilada y medida ese mismo día, la versión
  del día anterior daba los mismos.
- **Los botones de anuncio** escuchan al tutorial: uno construido con el pase de un oficio abierto salía vacío y no volvía al acabarlo.

## El cuerpo, los árbitros, el vestuario, la última pelea y las cartas (24-12-2026)

Petición del dueño: las cinco, optimizadas al máximo.

- **Cicatrices:** ceja, nariz, pómulo, frente, oreja, diente, mano, pie, rodilla y hombro, de cero a tres. Se operan la ceja y la nariz.
- **Árbitros:** antes el árbitro de una pelea no se guardaba y al abrir la partida salía otro. El estricto quita el punto a la primera.
- **Vestuario:** el consejo acierta según la calidad del equipo (0-100). Lo que se hace mueve la forma de la noche entre -1,2 y +3,5 puntos
  y los nervios entre 0,75 y 1,3 veces: se nota, no decide.
- **La última pelea:** cumplir la palabra suma al recuerdo; volver enseguida, resta.
- **Cartas:** serie de 18 al año (1 histórica, 4 de oro, 5 de plata, 8 comunes); sobre gratis de tres al mes con 70/23/6/1; tope de 500
  distintas. Las colecciones pagan entre $3.000 y $15.000.
- **Las caras de las cartas** se dibujan una vez, una por fotograma como mucho, y se guardan (`CaraGuardada`, 90 como mucho).

## «Media vida entrenando sin pelear» (24-12-2026)

Reseña de una estrella en Google Play (versión 1.0.4). Era verdad, y llevaba ahí desde antes. Dos callejones sin salida:

- **Libre y sin nadie:** la promotora que te corta pide ganar dos o tres seguidas en otra parte para volver a llamarte, y las demás piden
  nivel, reputación o victorias que ya no tenías. Un 0-4 cortado de la AFL no recibía ni una oferta en 400 días, ni en ninguno. Ahora, a los
  dos meses (`kAvancesHastaLaUltimaPuerta`), una de las pequeñas da dos peleas; a quien ya fue alguien, una con nombre (`_laUltimaPuerta`).
- **Con contrato y una deuda de entre $1.000 y $5.000:** no se programaban peleas y el rescate no salta hasta los $5.000. Ahora tardan más
  (`kAvancesConDeudas`, dos meses y medio), pero llegan. Lo dice el Inicio.
- También: un contrato sin peleas y sin renovar te deja libre a los dos meses, y lo que llevas esperando se guarda con la partida.
- `test/nunca_sin_pelear_test.dart`: diez casos límite. **Quien gana no cae nunca aquí:** por eso no salía jugando ni en los simuladores.

## Quien empieza en otro deporte va por otro camino (24-12-2026)

Aviso del dueño: empezando en judo o boxeo llegaban la invitación de la IMAF y el contrato de la AFL. Tres sitios:

- **Al abrir la partida:** la invitación la pone el constructor de `Manager` y la carga solo la quitaba con liga o de profesional.
  Ahora manda lo guardado (`leagueOffer` a null es null, también en la jaula).
- **Al caerse un combate** por lesión, por la revisión médica o por el peso: «no profesional» se tomaba por «en la IMAF», y eso te hacía
  profesional con el primer contrato de la AFL. Ahora se pregunta por `_enElImaf`. Sin dar el peso, multa como a cualquiera.
- **La noticia** del primer día («seleccionado para la IMAF»). `Manager.sinLaJaula` quita las tres cosas, y arregla al abrirlas las partidas
  que ya lo traían. Llamar tú a la IMAF desde Deportes sigue igual. `test/otro_camino_test.dart`.

## Las apps del móvil, a la misma altura, y los cromos del sobre (24-12-2026)

- Cada grupo de apps va en su página, con su título también si sigue en la siguiente, y las filas se aprietan un poco (hasta 72) si así entra
  una más. En el iPhone del dueño, de cinco páginas a tres. `test/movil_apps_test.dart` mide la altura de cada fila en cuatro tamaños.
- `CartasEnFila`: las cartas encogen si no caben. Dentro del marco del móvil hay unos 70 puntos menos que en pantalla: **lo que vaya en una app
  se prueba dentro del móvil, no suelto**. En un mismo sobre ya no sale dos veces la misma, con las mismas probabilidades.

## Repaso de coherencia de los otros deportes (24-12-2026)

Leídas enteras carreras y pantallas de los 21 deportes (`tool/sim/lector_test.dart` y `lector_pantallas_test.dart`, que marcan la palabra ajena).

- **Las marcas, los seguidores, la afición, cómo te ven y quién entrena contigo** miraban la liga de MMA: un campeón del mundo de judo cobraba
  $50 al mes de una marca de barrio. Ahora salen de `Manager.escaparate` (nivel del sitio, puesto, victorias y títulos del deporte del que
  vives; `escaparateEn`). **Para saber cómo de grande es alguien, `escaparate`, no `currentLeague?.prestige`.** El pódcast de las MMA y los
  guantes ya no patrocinan a quien no los usa.
- **Un torneo no es contra nadie:** el rival de `scheduledFight` es de relleno y salía en lesiones, historias y campamentos. `torneoDe(sf)` da
  el nombre del torneo; no se aplaza, se pierde.
- **Mensajes y breves de prensa** con versión por deporte: `clave@tapiz`, `@golpeo`, `@torneo`, `@velada`, `@otro` en `tool/bancos/*.py`
  (`Variador.claveEn`, `sufijosDe`). Sin versión, vale la de siempre.
- Un profesional de otro deporte ya se lesiona entrenando (se libraba como si fuera amateur); los menores siguen sin lesionarse.
- También: sparrings de pago, inocentadas, redes, agentes, academia, habilidades que suben los días sueltos y el pesaje.
- Lo vigila `test/coherencia_de_deportes_test.dart`, un año en cada deporte.

- Desde el 24-12-2026, cada amigo invitado (hasta diez) da tres segundas oportunidades (`Compras.regalarPorAmigo`, una vez por amigo).
  No se regala nada a cambio de una reseña: Google Play y la App Store lo prohíben.
