import 'dart:async';
import 'package:sensors_plus/sensors_plus.dart';
import 'package:permission_handler/permission_handler.dart';
import '../../domain/entities/step_data.dart';
import 'dart:math' as math;

/// DataSource para acelerómetro usando el plugin sensors_plus
/// - Usa el plugin oficial de Flutter para sensores
/// - Detecta pasos, actividad y caídas mediante el acelerómetro
abstract class AccelerometerDataSource {
  Stream<StepData> get stepStream;
  Future<void> startCounting();
  Future<void> stopCounting();
  Future<bool> requestPermissions();
}

class AccelerometerDataSourceImpl implements AccelerometerDataSource {
  StreamSubscription<AccelerometerEvent>? _accelerometerSubscription;
  final StreamController<StepData> _stepStreamController = StreamController<StepData>.broadcast();
  
  int _stepCount = 0;
  bool _isTracking = false;
  
  // Variables para detección de pasos
  double _lastMagnitude = 0;
  DateTime _lastStepTime = DateTime.now();
  
  @override
  Stream<StepData> get stepStream => _stepStreamController.stream;

  @override
  Future<void> startCounting() async {
    if (_isTracking) return;
    
    _isTracking = true;
    _stepCount = 0;
    _lastMagnitude = 0;
    _lastStepTime = DateTime.now();
    
    // Suscribirse al stream del acelerómetro
    _accelerometerSubscription = accelerometerEventStream().listen((AccelerometerEvent event) {
      _processAccelerometerData(event);
    });
  }

  @override
  Future<void> stopCounting() async {
    _isTracking = false;
    await _accelerometerSubscription?.cancel();
    _accelerometerSubscription = null;
  }

  void _processAccelerometerData(AccelerometerEvent event) {
    // Calcular la magnitud del vector de aceleración
    final double magnitude = math.sqrt(
      event.x * event.x + event.y * event.y + event.z * event.z
    );
    
    ActivityType activityType = ActivityType.stationary;
    
    // Detección de caídas (magnitud > 25 m/s²)
    if (magnitude > 25) {
      activityType = ActivityType.falling;
    }
    // Detección de carrera (magnitud > 15 m/s²)
    else if (magnitude > 15) {
      activityType = ActivityType.running;
      _detectStep(magnitude);
    }
    // Detección de caminata (magnitud > 11 m/s²)
    else if (magnitude > 11) {
      activityType = ActivityType.walking;
      _detectStep(magnitude);
    }
    
    _lastMagnitude = magnitude;
    
    // Emitir datos al stream
    _stepStreamController.add(StepData(
      stepCount: _stepCount,
      activityType: activityType,
      magnitude: magnitude,
    ));
  }
  
  void _detectStep(double currentMagnitude) {
    final now = DateTime.now();
    final timeSinceLastStep = now.difference(_lastStepTime).inMilliseconds;
    
    // Detectar pico (cambio de dirección en la magnitud)
    // Un paso ocurre cuando hay un pico y han pasado al menos 250ms
    if (timeSinceLastStep > 250 && currentMagnitude > _lastMagnitude + 1.5) {
      _stepCount++;
      _lastStepTime = now;
    }
  }

  @override
  Future<bool> requestPermissions() async {
    // En Android 13+ se requiere permiso para sensores de actividad
    final activityStatus = await Permission.activityRecognition.request();
    return activityStatus.isGranted || activityStatus.isLimited;
  }
  
  void dispose() {
    _accelerometerSubscription?.cancel();
    _stepStreamController.close();
  }
}
