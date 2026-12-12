# DOCUMENTO DE TRASPASO — MMA Manager (Flutter/Dart)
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
| `lib/premios.dart`, `lib/rueda_prensa.dart` | Gala anual, reinados y rueda de prensa: datos sin UI |
| `lib/home/*.dart` | `part`s de `home_screen`, cada uno una extensión de `_HomeScreenState`: `marco` (barras), `tab_inicio`, `tab_peleador`, `tab_gym`, `tab_ranking`, `tarjetas` (ofertas y decisiones), `movil` (apps del móvil), `resultado` |
| `lib/phone/phone_hub_screen.dart` | El móvil: `PhoneApp`, `PhoneHubScreen`, `phoneRoute` |
| `lib/theme/` | `app_theme.dart` (tokens, `OctagonBorder`, `AppTheme`), `promo_skin.dart` (colores por promotora), `app_transitions.dart` |
| `lib/widgets/kit.dart` | Componentes: `OctaCard`, `PanelCard`, `CtaButton`, `GhostButton`, `FilaLinea`, `TagChip`, `StatLine`, `DuelRow`, `FightPoster`, `TaleOfTheTape`, `fmtDinero`, `nombrePeso` |
| `lib/widgets/` | `anim.dart` (`Pressable`, `EntranceFade`), `glow_bar.dart`, `confetti_overlay.dart`, `sfx_hooks.dart`, `mma_fighter_card.dart` (`MmaColors` y el radar) |
| `lib/manager.dart` | Lógica de juego central |
| `lib/fight_engine.dart` | Motor de pelea, incluida la IA táctica (`decidirTactica`) |
| `lib/world_sim.dart` | Simulación anual del mundo: retiradas, promesas, ascensos |
| `lib/save_game.dart` | Guardado: versión, copia de seguridad, mundo aparte, marca de pelea en marcha |
| `lib/sfx_service.dart`, `lib/app_prefs.dart`, `lib/crash_log.dart` | Sonido y vibración, preferencias, registro de errores |
| `tool/` | `sfx/build_sfx.py` (efectos), `icon/build_icon.py` (icono) |
| `docs/` | Publicación: `release_checklist.md`, `privacy_policy.md`, `store_listing.md` |

---

## 3. IDENTIDAD VISUAL — "NOCHE DE VELADA"

Sustituye a "Combat OS". Estética de retransmisión, heredada de Draft to Glory:
casi negro, plano, sin brillos ni sombras, Oswald cursiva para titulares y Roboto
para el texto.

- **Colores:** siempre `AppColors` (`lib/theme/app_theme.dart`). `MmaColors` son
  alias históricos; en código nuevo se usa `AppColors`.
- **Piel de promotora:** el color principal lo da `AppTheme.skin` (`PromoSkin`).
  `skin.primary` para rellenos y `skin.ink` para texto, iconos y barras sobre
  fondo oscuro. El rival es siempre `AppTheme.rival`: azul, o rojo si la
  promotora del jugador ya viste de azul.
- **Forma:** la de BeStar Football: `CorteBorder`, rectángulo de lados rectos con
  solo la esquina inferior derecha cortada (tamaños en `AppCut`). Nada de esquinas
  redondeadas. `OctagonBorder` queda solo para el emblema del peleador, el botón
  del móvil y la jaula del menú.
- **Botones:** siempre `CtaButton` y `GhostButton`, nunca `ElevatedButton` suelto.
  `siguiente: true` pone la flecha detrás del texto. Las filas de menú son
  `FilaLinea`, con la línea de color en el lado.
- **Texto:** `AppTheme.display`, `.body`, `.stat`, `.label`, `.sectionHeader`.
- **Movimiento:** duraciones de `AppMotion`, pasadas por `AppMotion.of(context, d)`
  para que "reducir movimiento" las deje a cero.
- **Feedback:** sonido con `sfx(Sfx.x)` y vibración con `Haptics.x()`. Nunca
  `HapticFeedback` directo: un solo interruptor y un mapa de intensidades.

---

## 4. ARQUITECTURA DE LA UI

### Pestañas (`IndexedStack`) y móvil
```
0 - Inicio     decisiones, ofertas, cartel de la próxima pelea y acción del día
1 - Peleador   ficha con radar, legado, historial, atributos, habilidades
2 - Gimnasio   entrenamiento y campamento
3 - Ranking    por ligas, con las más importantes primero
Centro: móvil  14 apps (prensa, redes, marcas, banco, promotora, agente, esquina,
               negocios, clínica, agenda, logros, archivo, guía, ajustes)
```
Lo que está en el móvil no se repite en las pestañas. Las apps viven en otra ruta:
se repintan escuchando `_revision`, que sube con cada `setState` de `_HomeScreenState`.

### Flujo de una pelea
`_showWeighInDialog` → `_launchFight` → `FightScreen` (cartel, campana, combate,
telón) → `_asentarPelea` → `_mostrarResultado`. Una pelea empezada solo se abandona
tirando la toalla, que cuenta como derrota. Si la app se cierra a mitad de combate,
`_revisarPeleaInterrumpida` lo resuelve al volver: la disputa sin el jugador, o
respeta el desenlace si la pelea ya había terminado (`SaveGame.guardarDesenlace`).

### Métodos de acción
- `_postActionChecks()` → **llamar tras toda acción**
- `_recarga(fn)` → `setState` para las extensiones de `home/`
- `_showDebtRescueDialog()` → diálogo bloqueante si `money <= -5000`

---

## 5. SISTEMA DE ANUNCIOS (main.dart)

`AdService` usa AdMob real con los **ID de prueba** de Google. Para publicar hay
que poner los propios: ver `docs/release_checklist.md`.

```dart
AdService.initialize()   // tras runApp: consentimiento UMP y carga
AdService.showRewarded(ctx, title:, description:, rewardLabel:, onRewarded:)
AdService.showInterstitialIfNeeded(ctx)  // 30%, mínimo 5 minutos entre dos
AdService.coinsReward(rep)               // $5K/$10K/$15K/$20K
```

Reglas:
- Sin anuncio no hay recompensa. La simulación `_AdPreviewDialog` solo existe en
  depuración.
- `imprescindible: true` concede la recompensa aunque no haya anuncio. Solo para
  lo que bloquearía la partida (rescate por deuda).
- El intersticial tras una pelea se enseña al cerrar el resultado, no encima.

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

Es una app del móvil y un engranaje en el menú. Sonido, Vibración y Animaciones
van a `AppPrefs` y se aplican en toda la app. Abierta desde el móvil vive en un
`Navigator` anidado: para salir de la carrera hay que usar el `rootNavigator`.

---

## 10. SISTEMA DE TRADUCCIÓN

`lib/app_lang.dart`: `t('clave')`, `tf('clave', {...})` y `setLang`. Se ofrecen
tres idiomas (`kIdiomas`: es, en, pt). Las pantallas rediseñadas tienen textos
nuevos en español escritos directamente: traducirlos es la última tarea pendiente.

La narración del combate se genera en español y `_checkFinalization` reconoce el
final por sus palabras. Si se traduce en origen, el motor sigue cerrando la pelea
gracias a la red de seguridad de ese método, pero el método se vería como TKO.

---

## 11. ESTADO ACTUAL (NOVIEMBRE 2026)

Funciona y está probado: carrera completa, mundo que evoluciona, rediseño, móvil,
guardado con copia de seguridad, sonido y vibración. Ver el final de
`DATABASE_AUDIT.md` para lo medido.

Pendiente: traducción de los textos nuevos y lo que solo puede hacer el dueño del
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
8. **Toda traducción** pasa por `t('key')` — los textos nuevos en español directo son deuda hasta la tarea de traducción
9. **Ver lo que se pinta:** un test que renderiza widgets reales con las fuentes reales y guarda PNG detecta más que el analizador
10. **Probar en el emulador antes de dar algo por bueno:** el texto con `\$` en 135 frases, los diálogos legales vacíos, azul contra azul y el reloj descolocado pasaban todos los tests
11. **`flutter test` usa una fuente ancha:** un desborde ahí suele ser real con textos largos. `test/pantallas_360_test.dart` recorre todas las pantallas a 360 dp

---

## 13. PRÓXIMOS PASOS

- [ ] Traducir los textos nuevos de las pantallas rediseñadas
- [ ] Publicación: `docs/release_checklist.md`
- [ ] Sustituir las cuentas reales de las redes (`Manager._generateNpcPosts`)
