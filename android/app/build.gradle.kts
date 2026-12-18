import java.util.Properties

plugins {
    id("com.android.application")
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// Firma de release: se lee de android/key.properties (NO se sube a ningún
// repositorio). Sin ella, el APK de release se firma con la clave de debug
// para poder probarlo en el emulador; el paquete para Google Play (AAB) no se
// construye sin la clave buena: así no se sube nunca uno firmado con debug.
val keystoreProps = Properties().apply {
    val f = rootProject.file("key.properties")
    if (f.exists()) f.inputStream().use { load(it) }
}
val construyeParaLaTienda = gradle.startParameter.taskNames.any {
    it.contains("bundle", ignoreCase = true) && it.contains("release", ignoreCase = true)
}
if (construyeParaLaTienda && keystoreProps.getProperty("storeFile") == null) {
    throw GradleException(
        "Falta android/key.properties: el AAB para Google Play tiene que ir firmado con tu clave. " +
            "Mira docs/release_checklist.md, sección Firma."
    )
}

// El ID de la aplicación en AdMob (el que lleva "~"). Los de los dos bloques van
// en lib/main.dart, clase AdIds. Vacío, se usa el de prueba de Google, y el
// paquete para Google Play no se construye.
val admobDeLaApp = "ca-app-pub-1268808441017292~4799997469"
val admobDePrueba = "ca-app-pub-3940256099942544~3347511713"
if (construyeParaLaTienda) {
    if (admobDeLaApp.isEmpty()) {
        throw GradleException("Falta el ID de AdMob de la aplicación. Mira docs/release_checklist.md.")
    }
}

android {
    namespace = "com.bestar.mma"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_17.toString()
    }

    defaultConfig {
        // No se puede cambiar una vez publicada la app.
        applicationId = "com.bestar.mma"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
        manifestPlaceholders["admobAppId"] = admobDePrueba
    }

    signingConfigs {
        if (keystoreProps.getProperty("storeFile") != null) {
            create("release") {
                storeFile = rootProject.file(keystoreProps.getProperty("storeFile"))
                storePassword = keystoreProps.getProperty("storePassword")
                keyAlias = keystoreProps.getProperty("keyAlias")
                keyPassword = keystoreProps.getProperty("keyPassword")
            }
        }
    }

    buildTypes {
        release {
            if (admobDeLaApp.isNotEmpty()) manifestPlaceholders["admobAppId"] = admobDeLaApp
            signingConfig = signingConfigs.findByName("release") ?: signingConfigs.getByName("debug")
        }
        // La versión de medida (--profile) se instala como otra app: va firmada
        // con la clave de debug y, con el mismo paquete, obligaría a desinstalar
        // el juego (y su partida) para probar una demo de medida.
        maybeCreate("profile").applicationIdSuffix = ".perfil"
    }
}

flutter {
    source = "../.."
}
