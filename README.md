# 🏃‍♂️ Fitness Tracker App

Aplicación móvil de fitness desarrollada en **Flutter** que utiliza plugins oficiales para acceder a funcionalidades nativas del dispositivo. La app permite el seguimiento de actividad física mediante sensores nativos, autenticación biométrica, GPS y notificaciones.

---

## 📱 Funcionalidades

### 🔐 Autenticación Biométrica
- Login con huella dactilar o reconocimiento facial
- Soporte para fallback a PIN/patrón del dispositivo
- Implementado con el plugin **`local_auth`**

### 👟 Contador de Pasos
- Detección de pasos en tiempo real usando el acelerómetro
- Clasificación de actividad: quieto, caminando, corriendo
- Cálculo estimado de calorías quemadas
- Meta configurable (30 pasos) con notificación al alcanzarla
- Implementado con el plugin **`sensors_plus`**

### ⚠️ Detección de Caídas
- Algoritmo que detecta impactos fuertes (> 25 m/s²)
- Alerta inmediata con notificación push
- Basado en la magnitud del vector de aceleración

### 📍 Seguimiento GPS
- Trazado de ruta en tiempo real
- Visualización gráfica de la trayectoria
- Métricas: distancia recorrida, tiempo, velocidad promedio, calorías
- Filtros inteligentes de precisión GPS
- Implementado con el plugin **`geolocator`**

### 🔔 Notificaciones Push
- Notificaciones locales al alcanzar metas
- Alertas de caídas detectadas
- Implementado con el plugin **`flutter_local_notifications`**

---

## 🏗️ Arquitectura del Proyecto

La aplicación sigue los principios de **Clean Architecture**, separando las responsabilidades en tres capas principales:

```
lib/
├── features/                    # Funcionalidades por módulo
│   ├── auth/                   # Autenticación biométrica
│   │   ├── data/
│   │   │   └── datasources/    # Conexión con plugins (BiometricDataSource)
│   │   ├── domain/
│   │   │   ├── entities/       # Modelos (AuthResult)
│   │   │   └── usecases/       # Casos de uso (AuthenticateUser)
│   │   └── presentation/
│   │       ├── bloc/           # BLoC para estado
│   │       └── pages/          # UI (LoginPage)
│   │
│   ├── steps/                  # Contador de pasos
│   │   └── presentation/
│   │       └── widgets/        # StepCounterWidget
│   │
│   └── tracking/               # Seguimiento GPS
│       ├── data/
│       │   └── datasources/    # GpsDataSource
│       ├── domain/
│       │   └── entities/       # LocationPoint, Route
│       └── presentation/
│           └── widgets/        # RouteMapWidget
│
└── main.dart                   # Punto de entrada
```

### Capas de la Arquitectura

1. **Data Layer (Capa de Datos)**
   - **DataSources**: Implementaciones concretas que se comunican con los plugins
   - Manejo de errores y conversión de datos
   - Ejemplos: `BiometricDataSource`, `GpsDataSource`, `AccelerometerDataSource`

2. **Domain Layer (Capa de Dominio)**
   - **Entities**: Modelos de negocio puros (sin dependencias de Flutter)
   - **Use Cases**: Lógica de negocio específica
   - Ejemplos: `StepData`, `LocationPoint`, `AuthResult`

3. **Presentation Layer (Capa de Presentación)**
   - **BLoC/Cubit**: Gestión de estado con el patrón BLoC
   - **Widgets**: Componentes visuales de Flutter
   - **Pages**: Pantallas completas

---

## 🔌 Migración de Platform Channels a Plugins

### 📋 Estado Anterior (Platform Channels Personalizados)

Originalmente, la aplicación utilizaba **Platform Channels** personalizados con código nativo en Kotlin (Android). Esto requería:
- Implementación manual en `MainActivity.kt` (~500 líneas de código)
- Configuración de `MethodChannel` y `EventChannel`
- Sincronización de nombres entre Dart y Kotlin
- Mantenimiento de código nativo complejo

### ✅ Estado Actual (Plugins Oficiales)

Se realizó una **migración completa** a plugins oficiales de Flutter, eliminando todo el código de Platform Channels. Ahora `MainActivity.kt` tiene solo **17 líneas**.

| Funcionalidad | Antes (Platform Channel) | Después (Plugin) |
|---------------|-------------------------|------------------|
| **Autenticación Biométrica** | MethodChannel personalizado | `local_auth: ^2.3.0` |
| **GPS y Ubicación** | EventChannel + LocationManager | `geolocator: ^13.0.2` |
| **Acelerómetro** | EventChannel + SensorManager | `sensors_plus: ^6.1.0` |
| **Notificaciones** | MethodChannel + NotificationManager | `flutter_local_notifications: ^19.5.0` |

---

## 🚀 Instalación y Configuración

### Requisitos Previos
- Flutter SDK >=3.0.0
- Android Studio / VS Code
- Dispositivo Android físico (para sensores y GPS)
- Java 17+
- Gradle 8.1.1+

### 1. Clonar el Repositorio
```bash
git clone <repository-url>
cd flutter_app_fitness
```

### 2. Instalar Dependencias
```bash
flutter pub get
```

### 3. Configuración de Permisos (Android)

El archivo `AndroidManifest.xml` ya incluye todos los permisos necesarios:

```xml
<!-- Autenticación Biométrica -->
<uses-permission android:name="android.permission.USE_BIOMETRIC"/>

<!-- GPS y Ubicación -->
<uses-permission android:name="android.permission.ACCESS_FINE_LOCATION" />
<uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION" />

<!-- Sensores -->
<uses-permission android:name="android.permission.BODY_SENSORS"/>
<uses-permission android:name="android.permission.ACTIVITY_RECOGNITION"/>

<!-- Notificaciones -->
<uses-permission android:name="android.permission.POST_NOTIFICATIONS"/>
```

### 4. Configuración de MainActivity

**Antes (Con Platform Channels):**
```kotlin
class MainActivity: FlutterFragmentActivity() {
    // ~500 líneas de código nativo
    // MethodChannels, EventChannels, SensorManager, etc.
}
```

**Después (Con Plugins):**
```kotlin
class MainActivity: FlutterFragmentActivity() {
    // ¡Solo esto! Los plugins hacen todo el trabajo
}
```

> **Nota**: Se usa `FlutterFragmentActivity` en lugar de `FlutterActivity` porque el plugin `local_auth` lo requiere para mostrar el diálogo de autenticación biométrica.

### 5. Ejecutar la Aplicación
```bash
flutter run
```

---

## 📦 Dependencias Principales

```yaml
dependencies:
  # Gestión de estado
  flutter_bloc: ^8.1.3
  equatable: ^2.0.5
  
  # Inyección de dependencias
  get_it: ^7.6.4
  
  # Plugins nativos
  local_auth: ^2.3.0                    # Autenticación biométrica
  geolocator: ^13.0.2                   # GPS y ubicación
  sensors_plus: ^6.1.0                  # Acelerómetro y sensores
  flutter_local_notifications: ^19.5.0  # Notificaciones locales
  permission_handler: ^11.0.1           # Manejo de permisos
```

---

## 🔧 Funcionamiento de los Plugins

### 1️⃣ Plugin `local_auth` - Autenticación Biométrica

**DataSource Implementation:**
```dart
class BiometricDataSourceImpl implements BiometricDataSource {
  final LocalAuthentication _localAuth = LocalAuthentication();

  @override
  Future<bool> canAuthenticate() async {
    final canAuthenticateWithBiometrics = await _localAuth.canCheckBiometrics;
    final canAuthenticate = canAuthenticateWithBiometrics || 
                           await _localAuth.isDeviceSupported();
    return canAuthenticate;
  }

  @override
  Future<AuthResult> authenticate() async {
    final didAuthenticate = await _localAuth.authenticate(
      localizedReason: 'Por favor, autentícate para acceder a la app',
      options: const AuthenticationOptions(
        stickyAuth: true,
        biometricOnly: false, // Permite PIN/patrón como fallback
      ),
    );
    // ...
  }
}
```

**Ventajas sobre Platform Channels:**
- ✅ Multiplataforma (Android, iOS, Windows, macOS)
- ✅ Mensajes localizados automáticos
- ✅ Manejo de fallback integrado
- ✅ Sin código nativo requerido

---

### 2️⃣ Plugin `geolocator` - GPS y Ubicación

**DataSource Implementation:**
```dart
class GpsDataSourceImpl implements GpsDataSource {
  @override
  Stream<LocationPoint> get locationStream {
    const LocationSettings locationSettings = LocationSettings(
      accuracy: LocationAccuracy.high,
      distanceFilter: 0, // Recibe todas las actualizaciones
    );

    return Geolocator.getPositionStream(locationSettings: locationSettings)
        .map((Position position) => LocationPoint.fromPosition(position));
  }

  @override
  Future<bool> requestPermissions() async {
    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    return permission == LocationPermission.whileInUse || 
           permission == LocationPermission.always;
  }
}
```

**Configuración GPS Optimizada:**
- Precisión: `LocationAccuracy.high`
- Filtros de validación: accuracy < 50m, distancia mínima 1m
- Sin límite de tiempo (evita TimeoutException)

---

### 3️⃣ Plugin `sensors_plus` - Acelerómetro

**DataSource Implementation:**
```dart
class AccelerometerDataSourceImpl implements AccelerometerDataSource {
  StreamSubscription<AccelerometerEvent>? _accelerometerSubscription;
  final StreamController<StepData> _stepStreamController = 
      StreamController<StepData>.broadcast();
  
  int _stepCount = 0;

  @override
  Future<void> startCounting() async {
    _accelerometerSubscription = accelerometerEventStream()
        .listen((AccelerometerEvent event) {
      _processAccelerometerData(event);
    });
  }

  void _processAccelerometerData(AccelerometerEvent event) {
    // Calcular magnitud del vector
    final magnitude = sqrt(event.x * event.x + event.y * event.y + event.z * event.z);
    
    // Detectar caídas (> 25 m/s²)
    if (magnitude > 25) {
      activityType = ActivityType.falling;
    }
    // Detectar carrera (> 15 m/s²)
    else if (magnitude > 15) {
      activityType = ActivityType.running;
      _detectStep(magnitude);
    }
    // Detectar caminata (> 11 m/s²)
    else if (magnitude > 11) {
      activityType = ActivityType.walking;
      _detectStep(magnitude);
    }
    
    _stepStreamController.add(StepData(...));
  }
}
```

**Algoritmo de Detección de Pasos:**
- Detecta picos en la magnitud del acelerómetro
- Intervalo mínimo de 250ms entre pasos
- Cambio mínimo de 1.5 m/s² para validar paso

---

### 4️⃣ Plugin `flutter_local_notifications` - Notificaciones

**DataSource Implementation:**
```dart
class NotificationDataSourceImpl implements NotificationDataSource {
  final FlutterLocalNotificationsPlugin _notificationsPlugin = 
      FlutterLocalNotificationsPlugin();

  @override
  Future<void> initialize() async {
    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const initSettings = InitializationSettings(android: androidSettings);
    
    await _notificationsPlugin.initialize(initSettings);
    
    // Solicitar permisos en Android 13+
    final androidPlugin = _notificationsPlugin
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
    await androidPlugin?.requestNotificationsPermission();
  }

  @override
  Future<void> showNotification(String title, String body) async {
    const androidDetails = AndroidNotificationDetails(
      'fitness_goal_channel',
      'Metas Fitness',
      importance: Importance.high,
      priority: Priority.high,
    );
    
    await _notificationsPlugin.show(0, title, body, 
        NotificationDetails(android: androidDetails));
  }
}
```

**Inicialización en main.dart:**
```dart
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  final notificationDataSource = NotificationDataSourceImpl();
  await notificationDataSource.initialize();
  
  runApp(const FitnessApp());
}
```

---

## 🎯 Flujo de Datos - Ejemplo: Contador de Pasos

```
1. Usuario presiona "Iniciar" → UI (StepCounterWidget)
                ↓
2. Solicita permisos → AccelerometerDataSource.requestPermissions()
                ↓
3. Inicia conteo → AccelerometerDataSource.startCounting()
                ↓
4. Plugin sensors_plus → accelerometerEventStream()
                ↓
5. Stream de eventos → _processAccelerometerData(event)
                ↓
6. Cálculo de magnitud → Detección de actividad
                ↓
7. Emisión de StepData → _stepStreamController.add(data)
                ↓
8. Widget escucha → _subscription = dataSource.stepStream.listen(...)
                ↓
9. Actualiza UI → setState(() { _currentData = data; })
                ↓
10. Si meta alcanzada → NotificationDataSource.showNotification()
```

---

## 📊 Comparación: Platform Channels vs Plugins

| Aspecto | Platform Channels | Plugins Oficiales |
|---------|-------------------|-------------------|
| **Código Nativo** | ~500 líneas Kotlin | 0 líneas (todo manejado por plugins) |
| **Mantenimiento** | Alto (código manual) | Bajo (actualizaciones automáticas) |
| **Compatibilidad** | Solo Android | Multiplataforma |
| **Documentación** | Manual | Oficial de Flutter |
| **Testing** | Complejo | Simplificado con mocks |
| **Errores** | Manejo manual | Manejados por plugin |
| **Actualizaciones OS** | Requiere modificación | Soportado automáticamente |

---

## 🔍 Debugging y Logs

La aplicación incluye logs detallados para cada funcionalidad:

**GPS:**
```
📍 GPS: lat=19.4326010, lon=-99.1332010, acc=12.5m
✅ Punto agregado. Δ: 5.23m, Acc: 12.5m, Total: 0.052km
```

**Acelerómetro:**
```
👣 Paso detectado! Total: 25, Magnitud: 13.2 m/s²
⚠️ ¡CAÍDA DETECTADA! Magnitud: 27.8 m/s²
```

**Autenticación:**
```
✅ Autenticación biométrica exitosa
❌ Error: Usuario canceló la autenticación
```

---

## 🧪 Testing

### Requerimientos para Pruebas
- **Autenticación Biométrica**: Dispositivo con sensor de huella dactilar
- **GPS**: Probar al aire libre (no funciona bien en interiores)
- **Acelerómetro**: Dispositivo físico (emulador no soporta sensores reales)
- **Notificaciones**: Android 13+ para permisos

### Cómo Probar Cada Funcionalidad

**1. Autenticación Biométrica**
- Ejecutar la app
- En pantalla de login, presionar "Autenticar con Huella"
- Colocar dedo en sensor

**2. Contador de Pasos**
- Autenticarse
- En sección "Contador de Pasos", presionar "Iniciar"
- Caminar normalmente (el teléfono debe estar en movimiento)
- Observar incremento de pasos en tiempo real

**3. Detección de Caídas**
- Con el contador iniciado
- Simular caída: sacudir fuertemente el dispositivo
- Aparecerá notificación de alerta

**4. GPS**
- Ir al exterior (área abierta)
- En sección "Ruta GPS", presionar "Iniciar"
- Esperar 5-10 segundos (mensaje: "Buscando señal GPS...")
- Caminar en línea recta al menos 20 metros
- Observar trayectoria dibujándose en tiempo real

---

## 🐛 Troubleshooting

### GPS no funciona / TimeoutException
- ✅ Asegúrate de estar en exteriores
- ✅ Verifica que el GPS esté activado en ajustes del dispositivo
- ✅ Acepta permisos de ubicación cuando se soliciten
- ✅ Espera 10-15 segundos la primera vez (GPS tarda en inicializar)

### Notificaciones no aparecen
- ✅ Verifica permisos de notificación en ajustes del dispositivo (Android 13+)
- ✅ Asegúrate que la app se haya iniciado correctamente (logs deben mostrar "Notificaciones inicializadas")

### Contador de pasos no funciona
- ✅ Usa un dispositivo físico (emulador no tiene sensores reales)
- ✅ Acepta permisos de actividad física cuando se soliciten
- ✅ El dispositivo debe estar en movimiento (no sirve agitar solo)

### Error de compilación
- ✅ Ejecuta `flutter clean` y `flutter pub get`
- ✅ Verifica versión de Java 17+
- ✅ Actualiza Android Gradle Plugin si es necesario

---

## 📝 Configuración de Gradle

**Versiones utilizadas:**
```gradle
// android/settings.gradle.kts
android.application: 8.7.3
org.jetbrains.kotlin.android: 2.1.0

// android/app/build.gradle.kts
compileSdk: 35
targetSdk: 35
minSdk: definido por Flutter
Java: VERSION_17
coreLibraryDesugaring: 2.1.4
```

---

## 👥 Contribución

Este proyecto fue desarrollado como parte de un curso de Aplicaciones Móviles, demostrando:
- Implementación de Clean Architecture en Flutter
- Uso de plugins oficiales vs Platform Channels personalizados
- Gestión de estado con BLoC
- Integración de sensores nativos
- Manejo de permisos en tiempo de ejecución

---

## 📄 Licencia

Este proyecto es de uso educativo.

---

## 🔗 Enlaces Útiles

- [Documentación Flutter](https://docs.flutter.dev/)
- [Plugin local_auth](https://pub.dev/packages/local_auth)
- [Plugin geolocator](https://pub.dev/packages/geolocator)
- [Plugin sensors_plus](https://pub.dev/packages/sensors_plus)
- [Plugin flutter_local_notifications](https://pub.dev/packages/flutter_local_notifications)
- [Clean Architecture en Flutter](https://resocoder.com/2019/08/27/flutter-tdd-clean-architecture-course-1-explanation-project-structure/)
- [BLoC Pattern](https://bloclibrary.dev/)
