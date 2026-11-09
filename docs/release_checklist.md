# Checklist para publicar MMA Manager (Android)

El código ya está preparado. Lo que queda son pasos que solo puedes hacer tú: cuentas, claves y
textos legales.

## 1. Ya hecho en el código
- [x] Consentimiento RGPD/UMP al iniciar, y "Opciones de privacidad de anuncios" en Ajustes (solo aparece si el formulario lo exige).
- [x] Sin anuncio no hay recompensa simulada en release: solo en depuración.
- [x] `applicationId` `com.mmamanager.game` (cámbialo antes de publicar si quieres otro: después no se puede). El `namespace` sigue siendo `com.example.mma_manager` y no afecta a la tienda.
- [x] Firma de release leída de `android/key.properties` (plantilla: `android/key.properties.example`).
- [x] Icono y arranque oscuro (`python tool/icon/build_icon.py` los regenera). Icono de 512 px en `docs/store/icon_512.png`.
- [x] Guardado con copia de seguridad y registro de errores en Ajustes.

## 2. Firma
1. Crea la clave. Guarda el .jks y las contraseñas en un sitio seguro: si la pierdes no podrás actualizar la app.
   `keytool -genkey -v -keystore android/mmamanager-release.jks -keyalg RSA -keysize 2048 -validity 10000 -alias mmamanager`
2. Copia `android/key.properties.example` a `android/key.properties` y rellénalo.
3. Construye: `flutter build appbundle --release` genera `build/app/outputs/bundle/release/app-release.aab`.

## 3. AdMob
- [ ] Crea la app y dos bloques (intersticial y recompensado) en AdMob.
- [ ] `android/app/src/main/AndroidManifest.xml`: sustituye el App ID de prueba. Si es inválido, la app se cierra al arrancar.
- [ ] `lib/main.dart`, clase `AdIds`: sustituye los ID de prueba.
- [ ] AdMob → Privacidad y mensajes: crea el mensaje de consentimiento para UE y Reino Unido.

## 4. Play Console
- [ ] URL de la política de privacidad: `docs/privacy_policy.md`, poniendo antes tu correo.
- [ ] Formulario "Seguridad de los datos": sección 5.
- [ ] Anuncios: marca "Contiene anuncios".
- [ ] Clasificación de contenido (IARC): hay violencia de deporte de contacto, sin gráficos realistas. Respóndelo con cuidado: el resultado dependerá de eso.
- [ ] Público objetivo: 13+.
- [ ] Ficha de la tienda: textos en `docs/store_listing.md`, capturas, icono de 512 px y gráfico de funciones de 1024 x 500.
- [ ] Prueba cerrada: las cuentas personales nuevas exigen 12 testers durante 14 días antes de producción.

## 5. Seguridad de los datos
- ¿Recoge o comparte datos? **Sí**, por AdMob.
- Datos recopilados: **identificadores de dispositivo** (ID de publicidad) y **diagnóstico** (los de AdMob). Finalidad: publicidad. Compartidos con Google AdMob.
- Cifrado en tránsito: sí. La partida es local: se borra desinstalando.
- No se recogen: nombre, correo, ubicación precisa, contactos, fotos ni datos financieros.

## 6. Marca
Los peleadores y promotoras llevan nombres alterados, pero las redes del juego citan cuentas reales
(Ariel Helwani, Joe Rogan, ESPN, Sherdog, Tapology) en `Manager._generateNpcPosts`. Es un riesgo de
marca y de imagen: conviene sustituirlas antes de publicar, igual que se hizo con los peleadores.
