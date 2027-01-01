# Checklist para publicar BeStar MMA (Android)

Actualizada el 1 de diciembre de 2026. El código está preparado; lo que queda son pasos que solo
puedes hacer tú (cuentas, claves, capturas) y el APK/AAB, que se construye al final.

## 1. Ya hecho en el código
- [x] `applicationId` y `namespace` **`com.bestar.mma`** (no se puede cambiar una vez publicada).
- [x] Versión `1.1.0+15` en `pubspec.yaml` (nombre 1.1.0, código 15); novedades para pegar, en `docs/novedades_1.1.0.md`. Súbela en cada envío a la tienda.
- [x] Firma de release leída de `android/key.properties` (plantilla: `android/key.properties.example`).
      `key.properties` y los `.jks` están en `android/.gitignore`. **El AAB no se construye sin la clave
      buena**: falla con un aviso en vez de firmarse con la de depuración. El APK de pruebas sí.
- [x] Consentimiento RGPD/UMP al iniciar, y "Opciones de privacidad de anuncios" en Ajustes.
- [x] Sin anuncio no hay recompensa simulada en release: solo en depuración.
- [x] Icono y arranque oscuro (`python tool/icon/build_icon.py`). Icono de 512 px en `docs/store/icon_512.png`.
- [x] Gráfico de funciones de 1024 x 500 en español, inglés y portugués: `docs/store/feature_graphic*.png`
      (`python tool/icon/build_feature.py`).
- [x] Guardado con copia de seguridad y registro de errores en Ajustes.
- [x] Nombres: peleadores y promotoras retocados dentro del juego; los reales van fuera, en el paquete de
      la comunidad (sección 7). Las redes del juego ya no citan cuentas ni periodistas reales: los medios
      y firmas son inventados (`lib/medios.dart`).
- [x] Guía del juego al día (app Guía del móvil), con su parte de entrenador, que se abre sola la
      primera vez que entras entrenando.
- [x] Política de privacidad (`docs/privacy_policy.md`) y su página lista para colgar
      (`docs/privacidad/index.html`), con el contacto Altanovagames@gmail.com.
- [x] Ficha de la tienda en tres idiomas: `docs/store_listing.md`.
- [x] Juego entero en español, inglés y portugués. La primera vez sale el idioma del móvil (español
      también para catalán, gallego y euskera; inglés para el resto) y se cambia en Ajustes. Antes de
      cada envío: `flutter test test/traduccion_test.dart` (falla si hay texto sin traducir). En la
      ficha de Play Console, declarar los tres idiomas.

## 2. Firma
1. Crea la clave: `powershell -ExecutionPolicy Bypass -File android\crear_clave.ps1`. Pide una contraseña
   y deja `android/bestar-release.jks` y `android/key.properties`, que git ignora. Guarda una copia de los
   dos fuera del ordenador: sin la clave no se pueden subir actualizaciones.
2. En Play Console, deja activada la firma de apps de Google Play (Play App Signing): tu clave es la de
   subida y Google guarda la de firma (si pierdes la tuya, se puede pedir otra).
3. Construye: `flutter build appbundle --release` deja `build/app/outputs/bundle/release/app-release.aab`.

## 3. AdMob
- [x] Crea la app (Android, "BeStar MMA") y **dos** bloques: uno **Intersticial** y uno **Recompensado**.
      Nada más: no hay banners, nativos ni de inicio de aplicación.
- [x] El ID de la aplicación (con `~`), en `android/app/build.gradle.kts` (`admobDeLaApp`).
- [x] Los de los dos bloques (con `/`), en `lib/config_anuncios.dart`. En depuración y en las versiones
      de medida se usan los de prueba. Sin el de la aplicación, el AAB no se construye.
- [x] AdMob → Privacidad y mensajes → Normativa europea: el mensaje está publicado (comprobado el 8-12-2026
      en el emulador haciendo como si fuera la UE: sale el formulario con "Consentir / No consentir").
- [ ] `docs/privacidad/app-ads.txt` en la raíz del dominio que pongas como web del desarrollador en Play Console.
- [ ] Con los ID reales no pulses tus propios anuncios (en el emulador siempre salen los de prueba; en tu
      móvil, añádelo como dispositivo de prueba en AdMob).

### Mediación: AppLovin, Unity Ads y Pangle (24 de diciembre de 2026)
El código ya está (`gma_mediation_*`, `lib/consentimiento_redes.dart`); sin lo de abajo solo sirve AdMob.
Probado en el emulador con la versión de publicación: abre, el "sí" y el "no" del formulario llegan a AppLovin
y a Unity, y el recompensado se ve y da el premio. No se ha visto un anuncio de las tres redes (faltan las
cuentas) ni se ha compilado en iOS.
- [ ] Cuenta y app (Android y iOS) en AppLovin, Unity Ads y Pangle. Datos que pide AdMob: AppLovin, SDK Key;
      Unity, Game ID y Placement ID; Pangle, App ID y Ad Placement ID. Elegir "bidding" en todas.
- [ ] AdMob → Mediación → Crear grupo: uno por formato y sistema (cuatro), con las tres redes en pujas.
- [ ] AdMob → Privacidad y mensajes: que estén "AppLovin Corp.", "Unity Ads" y "Pangle DSP" en los socios de
      anuncios, en Europa y en Estados Unidos.
- [ ] Las líneas de `app-ads.txt` que dé cada red, detrás de la de Google.
- [ ] Subir `docs/privacidad/index.html` a la web: ya nombra a las tres redes.
- [ ] Seguridad de los datos y Privacidad de la app (sección 6).
- [ ] Probar cada red con el inspector de anuncios de AdMob, en un móvil puesto como dispositivo de prueba.
- AppLovin y Pangle no admiten menores: el público declarado, 13 años o más.

### Si los anuncios no dan dinero (8 de diciembre de 2026)
En el panel salían 283 solicitudes, 74% de respuesta y **0 impresiones**, y en el móvil "no hay anuncios
disponibles". Lo comprobado en el emulador con el build de publicación: pide, carga y enseña el recompensado
(anuncio de prueba, porque el emulador siempre es aparato de prueba) y da la recompensa. Muchas de esas
solicitudes respondidas serán del emulador, y los anuncios de prueba no pagan.
En un móvil de verdad, lo que suele faltar en una app nueva:
- [ ] **Publicarla en Google Play y vincularla en AdMob** (Aplicaciones → la app → Configuración → Añadir
      tienda). Hasta que AdMob la revisa y la aprueba, sirve muy pocos anuncios o ninguno: "no hay anuncios".
- [ ] `app-ads.txt` en la web del desarrollador (sección 4).
- [ ] Si en el móvil se pulsó "No consentir", Google sirve "anuncios limitados" y casi no llegan. Se cambia en
      Ajustes → Opciones de privacidad de anuncios.
- [ ] Para probar en tu móvil sin riesgo: AdMob → Configuración → Dispositivos de prueba. El identificador
      sale en el registro (`adb logcat | grep "addTestDeviceHashedId"`).
- El juego deja rastro en el registro: `adb logcat | grep "\[anuncios\]"` dice si falta el consentimiento y
  el código de cada fallo de carga (3 = no hay anuncio que servir, lo normal sin aprobar).
- Para ver el formulario europeo desde fuera de la UE: build con
  `--dart-define=ANUNCIOS_UE=<id cifrado del aparato>` (olvida el consentimiento al arrancar: solo para probar).

## 4. Privacidad
- [ ] Repositorio público **aparte**, `JuanMrtin.github.io`, solo con los dos archivos de `docs/privacidad/`
      (`index.html` y `app-ads.txt`). El del juego se queda privado: en uno público se ve todo, también el
      historial, y no se pueden esconder archivos sueltos.
- [ ] Pega `https://juanmrtin.github.io/` en Play Console → Contenido de la app → Política de privacidad, en
      el mensaje de AdMob y como web del desarrollador.

## 5. Play Console
- [ ] Crea la app con el nombre "BeStar MMA", idioma por defecto español (España), juego, gratis.
- [ ] Formulario "Seguridad de los datos": sección 6.
- [ ] Anuncios: marca "Contiene anuncios".
- [ ] Clasificación de contenido (IARC): violencia de deporte de contacto sin sangre realista ni
      gráficos detallados; nada de apuestas (quitadas en la versión 2); sin drogas, dopaje, alcohol ni tabaco (quitados en la versión 4); con
      **compras digitales: sí** (sin premios al azar). Respóndelo con cuidado: el resultado depende de eso.
- [ ] Público objetivo: 13+. No marcar que esté dirigida a niños.
- [ ] Ficha de la tienda en es, en y pt: textos en `docs/store_listing.md`, icono de 512 px, gráfico de
      funciones de cada idioma y capturas.
- [x] Capturas: ocho por idioma y por aparato (móvil, tableta de 7 y de 10 pulgadas) en
      `docs/store/capturas/<idioma>/<aparato>/`, sin nombres reales. Se rehacen con
      `test/capturas_tienda_test.dart` y `tool/tienda/build_capturas.py`.
- [ ] Prueba cerrada: las cuentas personales nuevas exigen 12 testers durante 14 días antes de producción.

## 6. Seguridad de los datos
- ¿Recoge o comparte datos? **Sí**, por AdMob.
- Datos que recoge y comparte AdMob (según su guía): **ubicación aproximada** (por la IP), **interacciones con la
  app**, **diagnóstico** y **registros de fallos**, e **ID de dispositivo**. Finalidades: publicidad,
  analíticas, y prevención del fraude y seguridad. No efímeros.
- Con la mediación, además (guía de Unity Ads): **historial de compras**, **ID de usuario** y **otra actividad
  en la app**, para publicidad y analíticas. AppLovin y Pangle no tenían su guía a la vista (24-12-2026):
  comprobarlo en su panel antes de declarar.
- Cifrado en tránsito: sí.
- La partida es local: se borra en Ajustes o desinstalando. No hay cuenta ni servidor propio.
- No se recogen: nombre, correo, ubicación precisa, contactos, fotos ni datos de pago (los gestiona Google Play).
- **Historial de compras:** sí, desde la versión 5 (funciones de la app). Se guarda en el dispositivo.
- La descarga de paquetes de la comunidad va a la dirección que escribe el jugador y no envía datos.

## 6 bis. Compras
Código en `lib/compras.dart` y `lib/tienda_screen.dart`. Los identificadores no se cambian nunca.

| ID del producto | Tipo | Precio | Nombre |
|---|---|---|---|
| `vip_sin_anuncios` | permanente | 2,99 € | Sin anuncios VIP |
| `editor_peleador` | permanente | 1,99 € | Editor de tu peleador |
| `tres_partidas` | permanente | 1,99 € | Tres partidas a la vez |
| `rejuvenecer` | de usar | 0,99 € | Rejuvenecer |
| `segunda_oportunidad` | de usar | 0,49 € | Segunda oportunidad |
| `segunda_oportunidad_3` | de usar | 0,99 € | Tres segundas oportunidades |
| `puesta_a_punto` | de usar | 0,49 € | Puesta a punto |
| `bolsa_campeon` | de usar | 0,99 € | Bolsa del campeón |
| `pack_leyenda` | permanente | 6,99 € | Pack Leyenda (desde la versión 6) |
| `pack_combate` | de usar | 2,99 € | Pack de combate (desde la versión 6) |

- [ ] Perfil de pagos de comerciante en Play Console (datos bancarios y fiscales: solo tú).
- [ ] Sube el AAB 5 a una prueba: sin un AAB con el permiso de facturación no deja crear productos.
- [ ] Monetizar → Productos → Productos únicos: crea los diez con esos ID y **actívalos**. En Google todos
      son "producto único"; que se gasten o no lo decide el juego.
- [ ] Configuración → Pruebas de licencia: añade tu correo, y compra cada uno sin que te cobren.
- [ ] iOS: los mismos ID en App Store Connect (consumible o no consumible).

## 7. El paquete de los nombres reales
El juego sale con los nombres retocados. Los reales van en `paquetes/nombres_reales.json` y se publican
**fuera del juego y fuera de la tienda**, como paquete de la comunidad. Cómo publicarlo y cómo se instala:
`paquetes/LEEME.md`. No lo enlaces desde la ficha de Google Play.

## 8. Antes de cada envío
- [ ] `flutter test` entero en verde.
- [ ] Subir `version` en `pubspec.yaml` (el número tras el `+` tiene que crecer siempre).
- [ ] Jugar un rato el build de release en el emulador: una pelea, el resultado y el móvil.

## 9. iOS (publicado; esto es para actualizar)
- Paquete `com.bestar.mma`. Desde el 28-4-2026 Apple pide **Xcode 26** o posterior; mínimo iOS 15
  (lo exige Flutter 3.47; la 1.2.0 se subió con Flutter 3.47.2).
- [x] Lista completa de SKAdNetwork de Google (50), y nada de Google Play en pantalla en un iPhone (`enIos` en
      `lib/cuenta.dart`, `test/iphone_test.dart`).
- En el Mac: `git pull`, `flutter clean`, `flutter pub get`, `cd ios`, `pod install --repo-update`, `cd ..`,
  `flutter build ipa --release`; se sube con Transporter o desde Xcode, Organizer.
- El número tras el `+` tiene que ser mayor que el último subido a App Store Connect.
- Capturas: `docs/store/capturas_ios/<idioma>/iphone_6_9` (1290 x 2796), `iphone` e `ipad`.
- [ ] El mensaje IDFA en AdMob.
