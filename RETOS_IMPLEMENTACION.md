# Guía de Implementación: Retos de Fitness App

Este documento detalla paso a paso cómo se implementaron las funcionalidades de **Notificaciones Push Nativas** y **Detección de Caídas** utilizando Platform Channels en Flutter y Android (Kotlin).

---

## 🔔 Reto 1: Notificaciones Push Nativas

**Objetivo**: Enviar una notificación local cuando el usuario supere la meta de 30 pasos.

### 1. Configuración de Dependencias y Permisos

**Archivo**: `pubspec.yaml`
Se agregó la dependencia para gestión básica (opcional, pero recomendada para futuros usos):

```yaml
dependencies:
  flutter_local_notifications: ^18.0.1
```

**Archivo**: `android/app/src/main/AndroidManifest.xml`
Se agregó el permiso necesario para Android 13+ (API 33):

```xml
<uses-permission android:name="android.permission.POST_NOTIFICATIONS"/>
```

### 2. Definición del Platform Channel

**Archivo**: `lib/core/platform/platform_channels.dart`
Se definió una constante para evitar errores de tipeo:

```dart
static const String notification = 'com.tuinstituto.fitness/notification';
```

### 3. Implementación Nativa (Android/Kotlin)

**Archivo**: `MainActivity.kt`

1.  **Crear Canal de Notificaciones**: Android 8.0+ requiere canales.

    ```kotlin
    private fun setupNotificationChannel(flutterEngine: FlutterEngine) {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val channel = NotificationChannel(
                "fitness_goal_channel",
                "Metas Fitness",
                NotificationManager.IMPORTANCE_DEFAULT
            )
            // ... registrar canal en NotificationManager
        }
        // ... configurar MethodChannel
    }
    ```

2.  **Mostrar Notificación**: Se usó `NotificationCompat.Builder` y `NotificationManagerCompat`.
    ```kotlin
    private fun showNativeNotification(title: String, body: String) {
        // Verificar permisos y construir notificación
        val builder = NotificationCompat.Builder(this, "fitness_goal_channel")
            .setSmallIcon(R.mipmap.ic_launcher)
            .setContentTitle(title)
            .setContentText(body)
            .setPriority(NotificationCompat.PRIORITY_DEFAULT)

        NotificationManagerCompat.from(this).notify(100, builder.build())
    }
    ```

### 4. Integración en Flutter

**Archivo**: `lib/features/auth/data/datasources/notification_datasource.dart`
Se creó una clase para invocar el método nativo:

```dart
await _channel.invokeMethod('showNotification', {'title': title, 'body': body});
```

**Archivo**: `lib/features/steps/presentation/widgets/step_counter_widget.dart`
Se agregó la lógica de negocio en el listener del stream de pasos:

```dart
if (data.stepCount > 30 && !_goalReached) {
  _goalReached = true;
  _notificationDataSource.showNotification('¡Meta alcanzada!', 'Has superado los 30 pasos.');
}
```

---

## ⚠️ Reto 2: Detección de Caídas

**Objetivo**: Detectar impactos fuertes (> 25 m/s²) usando el acelerómetro y alertar al usuario.

### 1. Modificación del Algoritmo (Android)

**Archivo**: `MainActivity.kt`
Dentro del `SensorEventListener` del acelerómetro, se añadió la detección de picos de fuerza G:

```kotlin
// Calcular magnitud total del vector de aceleración
val magnitude = sqrt((x * x + y * y + z * z).toDouble())

// RETO 2: DETECCIÓN DE CAÍDAS
if (magnitude > 25) { // Umbral de 25 m/s²
    newActivityType = "falling"

    // Alerta inmediata nativa
    showNativeNotification(
        "¡ALERTA DE CAÍDA!",
        "Se ha detectado un impacto fuerte de ${String.format("%.2f", magnitude)} m/s²"
    )
}
```

### 2. Actualización del Modelo de Datos (Dart)

**Archivo**: `lib/features/auth/domain/entities/step_data.dart`
Se actualizó el enum `ActivityType` para incluir el nuevo estado:

```dart
enum ActivityType {
  stationary,
  walking,
  running,
  falling, // Nuevo estado
}
```

### 3. Actualización de la Interfaz (Flutter)

**Archivo**: `lib/features/steps/presentation/widgets/step_counter_widget.dart`
Se modificó la UI para reaccionar visualmente al estado de caída:

- **Icono**: `Icons.warning`
- **Color**: `Colors.red`
- **Texto**: "¡CAÍDA!"

```dart
color: _currentData?.activityType == ActivityType.falling
    ? Colors.red
    : Colors.blue,
```

---

## ✅ Resumen

Con estas implementaciones, la aplicación ahora es capaz de:

1.  Comunicarse bidireccionalmente con Android nativo.
2.  Enviar notificaciones del sistema bajo demanda.
3.  Procesar datos de sensores en tiempo real para detectar eventos críticos como caídas.
