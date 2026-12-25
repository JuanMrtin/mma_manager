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

Todavía no lo usa ninguna pantalla.

## Reglas acordadas

- **Peleador**: nuevo, solo del online, un peso al principio. Se elige estilo (todos suman +5;
  se puede cambiar una vez por temporada) y se reparten 480 puntos (48 a 80 cada uno).
- **Temporadas** de 14 días. Cinco divisiones con tope de total: 484, 488, 492, 496 y 504.
  Al cerrar la temporada se baja una división y el peleador se conserva.
- **Puntos** (0 a 100): +20 ganar, +4 si es antes del límite, −16 perder. Con 100 se sube;
  dos veces bajo cero, se baja.
- **Mejoras**: la n cuesta 100 + 20(n−1) monedas; 24 en total; ningún atributo pasa de 88.
  Victoria 60, empate 50, derrota 40; desde la novena pelea de la semana, una cuarta parte.
- **Pagar** solo adelanta hasta el tope de la división. Las compras de la carrera no valen online.
- **Emparejamiento**: en vivo; a los 30 s, contra la copia de un ausente. Al ausente no le cuenta
  nada. Quien empieza conectado y se va, sí: la máquina termina por él.
- **Pelea**: 3 asaltos de 1 minuto en pantalla, 15 s entre asaltos para elegir táctica y
  consejo. Sin elegir, se sigue igual. La esquina es la misma para los dos.
- **Vista**: luchadores 2D, sin narración; vida, aire, asalto y reloj.

## Medido (diciembre de 2026, 3.000 peleas por cruce)

- Entre iguales, cada estilo gana de media entre el 48 % y el 51 %.
- En equilibrado sin penalización, esa táctica ganaba a todas (51-56 %). Con moral 97 en el
  asalto queda en 50-52 % (`kMoralEnEquilibrado`).
- El máximo de mejoras (+24, tres puntos de media) da un 65 % contra un peleador sin ninguna.
- Calcular una pelea cuesta unos 0,25 ms y da lo mismo en la máquina de Dart, compilada y en
  JavaScript (3.000 peleas comparadas). El JavaScript ocupa 295 KB.

## Falta

1. La función del servidor que avanza los asaltos y guarda el resultado.
2. ~~Sucesos golpe a golpe~~ Hecho: `guion_pelea.dart`, con acciones de una en una para que no se pisen.
3. Las pantallas y la animación de la pelea.
4. Tarea programada que cierra temporadas; peleas que se queden a medias.
5. Verificar compras con Google y Apple, borrar cuenta, filtro de nombres.
6. Actualizar `docs/privacy_policy.md` antes de publicar: hoy dice que no hay servidor propio.
