package com.bestar.mma

import android.os.Build
import android.os.Bundle
import io.flutter.embedding.android.FlutterActivity

class MainActivity : FlutterActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        // Sin fundido al quitar la pantalla de arranque: el emblema sigue en el
        // mismo sitio y la animacion del juego lo recoge (lib/arranque.dart).
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            splashScreen.setOnExitAnimationListener { it.remove() }
        }
        super.onCreate(savedInstanceState)
        aLaMayorVelocidad()
    }

    // Muchos moviles de 90 o 120 Hz dejan las aplicaciones a 60 si no lo piden:
    // el modo mas rapido de la pantalla, con la misma resolucion que ya tiene.
    // En ahorro de bateria manda el sistema.
    private fun aLaMayorVelocidad() {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.M) return
        @Suppress("DEPRECATION")
        val pantalla = windowManager.defaultDisplay ?: return
        val ahora = pantalla.mode
        val mejor = pantalla.supportedModes
            .filter { it.physicalWidth == ahora.physicalWidth && it.physicalHeight == ahora.physicalHeight }
            .maxByOrNull { it.refreshRate } ?: return
        if (mejor.refreshRate <= ahora.refreshRate) return
        window.attributes = window.attributes.apply { preferredDisplayModeId = mejor.modeId }
    }
}
