package com.example.flutter_app_fitness

import io.flutter.embedding.android.FlutterFragmentActivity

/**
 * MainActivity: punto de entrada de la aplicación Android
 * 
 * Extiende FlutterFragmentActivity (requerido por local_auth para biometría)
 * 
 * Usa solo plugins de Flutter (no Platform Channels personalizados):
 * - local_auth para autenticación biométrica
 * - geolocator para GPS
 * - sensors_plus para acelerómetro
 * - flutter_local_notifications para notificaciones
 */
class MainActivity: FlutterFragmentActivity() {
    // No se requiere código adicional
    // Los plugins manejan toda la funcionalidad nativa
}
