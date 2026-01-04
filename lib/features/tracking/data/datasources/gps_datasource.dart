import 'package:geolocator/geolocator.dart';
import '../../domain/entities/location_point.dart';

/// DataSource para GPS usando el plugin geolocator
/// - Usa el plugin oficial de Flutter para ubicación
/// - Soporta múltiples plataformas (Android, iOS, Web, etc.)
abstract class GpsDataSource {
  Future<LocationPoint?> getCurrentLocation();
  Stream<LocationPoint> get locationStream;
  Future<bool> isGpsEnabled();
  Future<bool> requestPermissions();
}

class GpsDataSourceImpl implements GpsDataSource {
  @override
  Future<LocationPoint?> getCurrentLocation() async {
    try {
      // Obtener la posición actual con alta precisión
      final Position position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.best,
          distanceFilter: 0, // Obtener siempre la mejor posición
        ),
      );

      return LocationPoint.fromPosition(position);
    } catch (e) {
      print('Error obteniendo ubicación: $e');
      return null;
    }
  }

  @override
  Stream<LocationPoint> get locationStream {
    // Stream de posiciones con configuración optimizada
    const LocationSettings locationSettings = LocationSettings(
      accuracy: LocationAccuracy.high, // Precisión alta pero no extrema
      distanceFilter: 0, // Sin filtro de distancia - recibir todas las actualizaciones
    );

    return Geolocator.getPositionStream(locationSettings: locationSettings)
        .map((Position position) => LocationPoint.fromPosition(position));
  }

  @override
  Future<bool> isGpsEnabled() async {
    return await Geolocator.isLocationServiceEnabled();
  }

  @override
  Future<bool> requestPermissions() async {
    // Verificar el estado actual del permiso
    LocationPermission permission = await Geolocator.checkPermission();
    
    if (permission == LocationPermission.denied) {
      // Solicitar permiso
      permission = await Geolocator.requestPermission();
      
      if (permission == LocationPermission.denied) {
        print('Permisos de ubicación denegados');
        return false;
      }
    }
    
    if (permission == LocationPermission.deniedForever) {
      print('Permisos de ubicación denegados permanentemente');
      return false;
    }
    
    // Permiso concedido (always o whileInUse)
    return true;
  }
}
