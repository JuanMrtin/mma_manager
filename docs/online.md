# Modo online: bases

El modo carrera (offline) no se toca. Todo lo del online son archivos nuevos:

| Sitio | Qué hay |
|---|---|
| `lib/online/reglas_online.dart` | Números y estilos del circuito, sin interfaz |
| `lib/online/pelea_online.dart` | Una pelea entera a partir de semilla, fichas y elecciones, con el motor de la carrera |
| `lib/online/guion_pelea.dart` | El guion de la pelea: cada acción con su milisegundo, para animarla. No sabe de dibujo |
| `test/online_test.dart` | Pruebas de lo anterior |
| `supabase/migrations/` | Base de datos: tablas, funciones y permisos |
| `supabase/tests/` | `npm i && npm test` (Postgres en memoria, sin cuenta de Supabase) |
| `supabase/motor/preparar.sh` | Copia `lib/` sin las piezas de Flutter para compilar el motor en el servidor |

## Reglas acordadas

- **Peleador**: nuevo, solo del online, un peso al principio. Se elige estilo (todos suman +5;
  se puede cambiar una vez por temporada) y se reparten 480 puntos (48 a 80 cada uno).
- **Temporadas** de 14 días. Siete divisiones (Amateur, Regional, Nacional, Continental, Mundial, Élite y Leyenda) con tope de total: 484, 487, 490, 493, 496, 500 y 504.
  Al cerrar la temporada el peleador se conserva.
- **Puntos**: metas por división de 800, 1200, 1600, 2000, 2500 y 3000. Ganar suma 30
  (35 antes del límite) y perder resta 15, 17, 19, 20, 22, 24 y 24 según la división.
  Al llegar a la meta, **combate de ascenso**: ganar sube (empiezas con el 10 % de la
  meta nueva), perder deja en el 70 %. Dos veces por debajo de 0 se baja. En Leyenda
  no hay meta: el 10 % mejor de cada temporada se lleva una corona.
- **Fin de temporada**: de Mundial hacia arriba se baja una división; por debajo no se
  pierde nada.
- **Marcas**: tres en cada camino (25, 50 y 75 % de la meta; en Leyenda, cada 300 puntos).
  Cada una desbloquea una mejora y no se pierde aunque bajen los puntos.
- **Mejoras**: la n cuesta 400 + 120(n−1) monedas (42.720 las 24: jugando 3 peleas al día vas una por detrás del tope); 24 en total; ningún atributo pasa de 88.
  Victoria 60, empate 50, derrota 40; desde la novena pelea de la semana, una cuarta parte.
- **Pagar** solo adelanta hasta el tope de la división. Las compras de la carrera no valen online.
- **Emparejamiento**: en vivo; a los 30 s, contra la copia de un ausente. Al ausente no le cuenta
  nada. Quien empieza conectado y se va, sí: la máquina termina por él.
- **Pelea**: 3 asaltos de 1 minuto en pantalla, 15 s entre asaltos para elegir táctica y
  consejo. Sin elegir, se sigue igual. La esquina es la misma para los dos.
- **Vista**: luchadores 2D, sin narración; vida, aire, asalto y reloj.

## Con otros

- **Racha**: desde la tercera victoria seguida, +5 puntos de división. El empate no la corta.
- **Revancha**: si te toca quien te ganó la última vez y le ganas, +10.
- **Misiones**: tres a la semana, rotando entre ocho.
- **Retar**: con un código de 6 letras. En directo si el otro está esperando; si no, contra su
  peleador guardado. No da ni quita nada.
- **Repeticiones**: cada pelea se comparte con un código. No enseña los atributos de nadie.
- **Salón**: al cerrar la temporada quedan los diez primeros y los mejores gimnasios.
- **Estilo**: apodo, color del pantalón (se abre por división), entrada y título ganado.
  Nada de esto cambia la pelea.

## Gimnasios y guerras

- Hasta 30 peleadores. El líder declara la guerra: 10, 20 o 30 contra los mismos.
- Se empareja con otro gimnasio del mismo tamaño y fuerza parecida; a los 30 s sin nadie, un
  gimnasio bot. Los huecos se llenan con sparrings.
- 24 horas, dos ataques cada uno a rivales distintos, contra su copia guardada.
- Estrellas: ganar antes del límite 3, a los puntos 2, empatar 1. Cuenta el mejor ataque sobre
  cada rival.
- Trofeos: +30 ganar, −15 perder, +5 empatar (la mitad contra un bot). Puntos de entrenamiento:
  150, 100 o 60 a quien haya peleado, además de 40 o 25 por ataque.

## Medido (diciembre de 2026, 3.000 peleas por cruce)

- Entre iguales, cada estilo gana de media entre el 48 % y el 51 %.
- En equilibrado sin penalización, esa táctica ganaba a todas (51-56 %). Con moral 97 en el
  asalto queda en 50-52 % (`kMoralEnEquilibrado`).
- El máximo de mejoras (+24, tres puntos de media) da un 65 % contra un peleador sin ninguna.
- Calcular una pelea cuesta unos 0,25 ms y da lo mismo en la máquina de Dart, compilada y en
  JavaScript (3.000 peleas comparadas). El JavaScript ocupa 295 KB.

## Cómo está hecho

- `lib/online/`: reglas, pelea, guion, dibujo (copia del resumen animado de la carrera: las mejoras
  de allí no llegan solas), pantallas y `red.dart` (servidor o práctica). No lo usa el juego offline.
- `supabase/`: cuatro migraciones, la función `pelea` y sus pruebas (`cd supabase/tests && npm test`).
  `functions/pelea/motor.js` es el motor compilado: tras tocar el motor o las reglas,
  `supabase/motor/construir.sh`.
- `.github/workflows/online.yml` analiza, prueba y deja capturas en la rama `online-capturas`.

## Probarlo

    flutter run -t lib/online/main_online.dart

Sin más, es la práctica contra la máquina, sin servidor.

## Con servidor (Supabase)

1. Crear un proyecto y activar «Anonymous sign-ins» en Authentication.
2. `supabase link`, `supabase db push` y `supabase functions deploy pelea`.
3. `flutter run -t lib/online/main_online.dart --dart-define=SUPABASE_URL=… --dart-define=SUPABASE_ANON_KEY=…`
4. Para que el plan gratis no se pause: llevar `.github/workflows/supabase-vivo.yml` a `main` y
   crear los secretos `SUPABASE_URL` y `SUPABASE_ANON_KEY` en GitHub.

Capacidad del plan gratis: 500.000 llamadas a funciones al mes. Cada pelea gasta unas pocas
decenas por jugador, así que da para varios miles de peleas al mes; medirlo con jugadores de verdad.

## Falta

1. Conectar un proyecto de Supabase y probar con dos móviles. El servidor está probado con
   Postgres en memoria; la función y la red, no contra Supabase de verdad.
2. Pagar para mejorar: verificar las compras con Google y Apple (la base ya tiene `abonar_compra`).
3. Entrada desde el menú del juego.
4. Actualizar `docs/privacy_policy.md` antes de publicar: hoy dice que no hay servidor propio.
5. La sesión es anónima: al reinstalar se pierde la cuenta.
6. El golpeo en el suelo se ve flojo.
