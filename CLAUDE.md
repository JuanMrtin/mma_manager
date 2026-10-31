# DOCUMENTO DE TRASPASO — MMA Manager (Flutter/Dart)
*Generado: Mayo 2026 | Última sesión activa*

---

## 1. OBJETIVO DEL PROYECTO

Juego móvil Android de gestión de carrera MMA, desarrollado en **Flutter/Dart**. El jugador crea un luchador, gestiona su carrera desde amateur hasta campeón mundial, firmando contratos, entrenando, peleando y manejando patrocinadores, agentes y su propio gimnasio.

**Repositorio local:** `C:/Users/JUANM/OneDrive/Documentos/GitHub/MMALife/mma_manager/lib/`

---

## 2. ARCHIVOS DEL PROYECTO

### Modificados en esta sesión (descargar de outputs):
| Archivo | Líneas | Descripción |
|---------|--------|-------------|
| `home_screen.dart` | ~5.721 | UI principal completa — todos los tabs |
| `main.dart` | ~2.423 | Menú, creación personaje, Settings, AdService |
| `manager.dart` | ~3.016 | Lógica de juego central |
| `save_game.dart` | ~287 | Serialización/deserialización |
| `fight_engine.dart` | ~1.327 | Motor de pelea |
| `gym.dart` | ~132 | Sistema de gimnasio |

### Añadidos después de este traspaso:
| Archivo | Descripción |
|---------|-------------|
| `random_events.dart` | Catálogo de decisiones (128) y momentos (45) |
| `retirement_screen.dart` | Pantalla de legado al final de la carrera |

### ⚠️ Esta lista estaba desactualizada
Decía que `fighter.dart` y `fighter_database.dart` no se tocaban. **Sí se tocan,
y mucho**: la base de peleadores se auditó liga por liga (2.401 peleadores) y
`fighter.dart` tiene ahora el sistema de talento y potencial, el instinto
finalizador y el legado. Los que siguen intactos son `agent.dart`,
`league.dart`, `shop.dart` y `app_lang.dart`.

### 📌 EL REGISTRO DE VERDAD ESTÁ EN `DATABASE_AUDIT.md`
Este documento describe la arquitectura y las convenciones, que siguen
valiendo. Pero todo el trabajo posterior —auditoría de la base, calibración del
motor de pelea contra medias reales de UFC, sistema de fin de carrera,
catálogo de eventos, rediseño de la interfaz y progresión— está medido y
documentado ahí. **Leerlo antes de tocar nada.**

---

## 3. PALETA DE COLORES — "COMBAT OS" (obligatoria, no cambiar)

```dart
// Fondos
Color(0xFF080E18)  // Scaffold background (void black azulado)
Color(0xFF0D1828)  // Cards principales
Color(0xFF0B1120)  // Surface / paneles
Color(0xFF0A1525)  // Stat boxes, elementos secundarios

// Bordes — SIEMPRE Border.all() con color uniforme
// NUNCA Border(top:X, left:Y) con borderRadius → CRASH
Color(0xFF1C2B40)  // Border estándar
Color(0xFF243550)  // Border hover/activo

// Acentos
Color(0xFF00E5FF)  // Cian neón — acento principal
Color(0xFFFFB300)  // Ámbar — dinero, anuncios
Color(0xFF00E5A0)  // Verde — positivo, éxito
Color(0xFFFF3D5A)  // Rojo — peligro, deuda

// Texto
Color(0xFFE8F4FF)  // Blanco frío — texto principal
Color(0xFF6A8AAA)  // Gris azulado — labels secundarios
Color(0xFF4A6078)  // Muted — texto inactivo
```

---

## 4. ARQUITECTURA DE LA UI

### Tabs (IndexedStack, 6 tabs):
```
0 - Inicio/Dashboard (panelDinero + panelPeleador + acciones)
1 - Perfil/Stats
2 - Gym/Campamentos
3 - Negocios (patrocinadores, agente, contrato)
4 - Social (redes sociales, menciones)
5 - Ranking por ligas
```

### Helpers universales en _HomeScreenState:
- `_secHeader(label, icon, {iconColor})` — header con barra vertical cian 3px + icono
- `_buildPrimaryActionButton(...)` — botón principal de acción
- `_buildBusinessSection({title, cardColor, bgColor, borderColor, child, sectionIcon})` — card con header bar oscuro
- `_rivalStatRow(label, value)` — fila de stat para ficha rival (ad)
- `_buildStatColumn(label, value)` — columna STR/GRP/CAR/REP en panelPeleador

### Métodos de acción y flujo:
- `_doSubSkillTraining()` → entrena subhabilidades
- `_executeCampWeek()` → semana de training camp
- `_restFatigue()` / `_restInjury()` → descanso
- `_postActionChecks()` → **llamar tras toda acción**; usa `addPostFrameCallback` para deuda/notificaciones
- `_showDebtRescueDialog()` → diálogo bloqueante si `money <= -5000`
- `_maybeShowAdNotification()` → 5% prob, solo si money < 50K
- `_buildMoneyAdCard(cardColor)` → tarjeta inline de notificación de monedas

---

## 5. SISTEMA DE ANUNCIOS (main.dart)

### AdService — Modo simulación (sin AdMob real):
```dart
AdService.initialize()         // llamar en main()
AdService.showRewarded(ctx, title, description, rewardLabel, onRewarded)
AdService.showInterstitialIfNeeded(ctx)  // 30% probabilidad interna
AdService.coinsReward(rep)     // $5K/$10K/$15K/$20K según reputación
```

### Para activar AdMob real:
1. `google_mobile_ads: ^5.x.x` en pubspec.yaml
2. Configurar AndroidManifest con App ID
3. Sustituir constantes en `AdIds` por IDs de producción
4. Descomentar código `// [REAL]` en `AdService`

### 10 puntos de anuncio:
| # | Ubicación | Tipo | Reward |
|---|-----------|------|--------|
| 1 | panelDinero | Recompensado | +$5K-$20K |
| 2 | Aviso fatiga | Recompensado | Fatiga → 0% |
| 3 | Calendario pelea | Recompensado | Ficha rival completa |
| 4 | Al abrir juego | Intersticial | — (30% prob) |
| 5 | Tras victoria | Intersticial | — (30% prob) |
| 6 | Panel lesión | Recompensado | Días baja ÷ 2 |
| 7 | Firmar liga | Recompensado | +5 Reputación |
| 8 | Mejorar gym | Recompensado | 20% descuento |
| 9 | Notif. inline | Card contextual | +dinero |
| 10 | Deuda ≤ -$5K | Bloqueante obligatorio | +$10K-$50K según rep |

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

```dart
// Arquitectura segura (no cambiar):
Scaffold(
  appBar: AppBar(...),  // AppBar estándar, NO PreferredSize manual
  body: SingleChildScrollView(  // NO ListView
    child: Column(children: [
      _section('IDIOMA', Icons.language),
      ..._langs.map((lang) => Container(...)),  // Lista vertical simple, NO GridView/Wrap
      _section('GRÁFICOS Y SONIDO', ...),
      _toggle(...), ...
      _section('LEGAL', ...),
      _tile(...), ...  // Política, Términos, Licencias (showLicensePage)
      _section('ZONA DE PELIGRO', ...),
      // Botón borrar con confirmación AlertDialog
    ]),
  ),
)
```

---

## 10. SISTEMA DE TRADUCCIÓN

```dart
// Global en main.dart:
String _appLang = 'es';
void setLang(String code) { _appLang = code; }
String t(String key) => _tr[key]?[_appLang] ?? _tr[key]?['es'] ?? key;

// 8 idiomas: es, en, fr, de, pt, ru, ja, ko
// Cambio de idioma: Settings → Navigator.pop(true) → HomeScreen → setState((){})
// ~40 claves en _tr map (menú, creación personaje, ajustes, legal, privacidad)
```

---

## 11. ESTADO ACTUAL (MAYO 2026)

### ✅ Funcionando:
- Menú principal con Combat OS aesthetic (icono cian, líneas decorativas)
- Settings sin crash (SingleChildScrollView + Column + lista vertical idiomas)
- Panel del peleador visible (bug const TextStyle corregido)
- Tab Negocios renderiza (border no uniforme corregido)
- Dinero formateado: $983.8K / $1.2M (no desborda)
- Badge anuncio en panelDinero: ▶ +20K
- Tarjeta notificación inline (misma estética que ofertas)
- Deuda ≤ -$5K → diálogo bloqueante inmediato con WillPopScope
- Curva de stats pronunciada + difficultyGrowthMult
- Tutorial con Material Icons + header Combat OS
- 10 puntos de anuncio (modo simulación)

### ⚠️ Pendiente / Conocido:
- `_InterstitialDialog` está en main.dart, se usa en home_screen via `import 'main.dart'`
- Tab Social y tab Ranking no verificados visualmente en última sesión
- IDs de AdMob son de **prueba** — cambiar para producción
- Verificar que `bonusReputation` se persiste en `save_game.dart`

---

## 12. REGLAS DE TRABAJO

1. **Verificar balance** siempre: `{` count == `}` count, `(` == `)`
2. **Leer líneas exactas** con `sed -n 'X,Yp'` antes de modificar
3. **Line endings `\r\n`** (Windows) — normalizar si hay mezcla
4. **Border.all() siempre** cuando hay borderRadius
5. **No usar `const` en TextStyle si el color viene de variable local**
6. **Fighter.reputation** → solo lectura; usar `manager.bonusReputation`
7. **`_postActionChecks()`** llamar tras toda acción que modifica manager
8. **Toda traducción** pasa por `t('key')` — nunca hardcodear strings de UI

---

## 13. PRÓXIMOS PASOS SUGERIDOS

- [ ] Verificar Tab Social (menciones, feed de posts)
- [ ] Verificar Tab Ranking (ligas, posiciones)
- [ ] Integrar AdMob real (cambiar `AdIds`, descomentar `[REAL]`)
- [ ] Testear flujo completo: pelea → victoria → intersticial 30%
- [ ] Verificar `bonusReputation` persiste en save_game.dart
- [ ] Posible: animaciones en panelPeleador, gráficas de progreso de stats
- [ ] Posible: más eventos inesperados (lesiones por sparring, ofertas especiales)
