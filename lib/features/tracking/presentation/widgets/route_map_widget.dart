import 'package:flutter/material.dart' hide Route;
import 'dart:async';
import '../../data/datasources/gps_datasource.dart';
import '../../domain/entities/location_point.dart';

class RouteMapWidget extends StatefulWidget {
  const RouteMapWidget({super.key});

  @override
  State<RouteMapWidget> createState() => _RouteMapWidgetState();
}

class _RouteMapWidgetState extends State<RouteMapWidget> {
  final GpsDataSource _dataSource = GpsDataSourceImpl();
  final Route _route = Route();

  StreamSubscription<LocationPoint>? _subscription;
  bool _isTracking = false;
  String _statusMessage = 'Presiona Iniciar';

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }

  Future<void> _toggleTracking() async {
    if (_isTracking) {
      _stopTracking();
    } else {
      await _startTracking();
    }
  }

  Future<void> _startTracking() async {
    final hasPermission = await _dataSource.requestPermissions();
    if (!hasPermission) {
      setState(() {
        _statusMessage = 'Permisos denegados';
      });
      return;
    }

    final gpsEnabled = await _dataSource.isGpsEnabled();
    if (!gpsEnabled) {
      setState(() {
        _statusMessage = 'Activa el GPS en ajustes';
      });
      return;
    }

    setState(() {
      _isTracking = true;
      _statusMessage = 'Buscando señal GPS...';
    });

    _subscription = _dataSource.locationStream.listen(
      (point) {
        print(
            '📍 GPS: lat=${point.latitude.toStringAsFixed(7)}, lon=${point.longitude.toStringAsFixed(7)}, acc=${point.accuracy.toStringAsFixed(1)}m');

        // Filtro de Precisión MUY PERMISIVO: acepta hasta 50m para capturar movimiento
        if (point.accuracy > 50) {
          print('⚠️ Punto ignorado por muy baja precisión: ${point.accuracy.toStringAsFixed(1)}m');
          return;
        }

        if (_route.points.isEmpty) {
          // Primer punto - siempre agregar sin importar precisión
          setState(() {
            _route.addPoint(point);
            _statusMessage = 'Tracking activo - ${_route.points.length} punto';
          });
          print('✅ Primer punto agregado (acc: ${point.accuracy.toStringAsFixed(1)}m)');
        } else {
          final lastPoint = _route.points.last;
          final distance = lastPoint.distanceTo(point);
          final timeDiff = point.timestamp.difference(lastPoint.timestamp).inSeconds;

          // Filtro de Distancia MÍNIMA: 1 metro (muy sensible)
          if (distance < 1) {
            print('🔵 Punto muy cercano: ${distance.toStringAsFixed(2)}m');
            return;
          }

          // Filtro de velocidad muy permisivo
          if (timeDiff > 0) {
            final calculatedSpeed = distance / timeDiff;
            if (calculatedSpeed > 100) { // 360 km/h - solo rechaza errores extremos
              print('⚠️ Salto GPS extremo ignorado: ${calculatedSpeed.toStringAsFixed(1)}m/s');
              return;
            }
          }

          // Agregar punto válido
          setState(() {
            _route.addPoint(point);
            _statusMessage = 'Tracking - ${_route.points.length} puntos - ${_route.distanceKm.toStringAsFixed(3)} km';
          });
          print('✅ Punto agregado. Δ: ${distance.toStringAsFixed(2)}m, Acc: ${point.accuracy.toStringAsFixed(1)}m, Total: ${_route.distanceKm.toStringAsFixed(3)}km');
        }
      },
      onError: (error) {
        print('❌ GPS Error: $error');
        // No mostrar error al usuario, solo en logs
        if (mounted && _route.points.isEmpty) {
          setState(() {
            _statusMessage = 'Buscando señal GPS...';
          });
        }
      },
    );
  }

  void _stopTracking() {
    _subscription?.cancel();
    _route.finish();

    setState(() {
      _isTracking = false;
      _statusMessage = 'Ruta finalizada';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Column(
        children: [
          // Header
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Ruta GPS',
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    ElevatedButton.icon(
                      onPressed: _toggleTracking,
                      icon: Icon(_isTracking ? Icons.stop : Icons.play_arrow),
                      label: Text(_isTracking ? 'Detener' : 'Iniciar'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor:
                            _isTracking ? Colors.red : Colors.green,
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  _statusMessage,
                  style: TextStyle(
                    color: _isTracking ? Colors.green : Colors.grey,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),

          // Mapa (Canvas)
          Container(
            height: 200,
            margin: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: Colors.grey[100],
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey[300]!),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: CustomPaint(
                painter: RoutePainter(route: _route),
                size: Size.infinite,
              ),
            ),
          ),

          const SizedBox(height: 16),

          // Métricas
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildMetric(
                  icon: Icons.straighten,
                  value: '${_route.distanceKm.toStringAsFixed(2)} km',
                  label: 'Distancia',
                ),
                _buildMetric(
                  icon: Icons.timer,
                  value: _formatDuration(_route.duration),
                  label: 'Tiempo',
                ),
                _buildMetric(
                  icon: Icons.speed,
                  value: '${_route.averageSpeed.toStringAsFixed(1)} km/h',
                  label: 'Velocidad',
                ),
                _buildMetric(
                  icon: Icons.local_fire_department,
                  value: '${_route.estimatedCalories.toStringAsFixed(0)}',
                  label: 'Calorías',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMetric({
    required IconData icon,
    required String value,
    required String label,
  }) {
    return Column(
      children: [
        Icon(icon, color: const Color(0xFF6366F1)),
        const SizedBox(height: 4),
        Text(value,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        Text(label, style: TextStyle(color: Colors.grey[600], fontSize: 12)),
      ],
    );
  }

  String _formatDuration(Duration duration) {
    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);
    final seconds = duration.inSeconds.remainder(60);

    if (hours > 0) {
      return '${hours}h ${minutes}m';
    }
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }
}

/// CustomPainter para dibujar la ruta
class RoutePainter extends CustomPainter {
  final Route route;

  RoutePainter({required this.route});

  @override
  void paint(Canvas canvas, Size size) {
    if (route.points.isEmpty) {
      final textPainter = TextPainter(
        text: const TextSpan(
          text: 'Sin datos de ruta',
          style: TextStyle(color: Colors.grey, fontSize: 14),
        ),
        textDirection: TextDirection.ltr,
      );
      textPainter.layout();
      textPainter.paint(
        canvas,
        Offset(
          (size.width - textPainter.width) / 2,
          (size.height - textPainter.height) / 2,
        ),
      );
      return;
    }

    // Calcular bounds con margen
    double minLat = route.points.first.latitude;
    double maxLat = route.points.first.latitude;
    double minLon = route.points.first.longitude;
    double maxLon = route.points.first.longitude;

    for (final point in route.points) {
      if (point.latitude < minLat) minLat = point.latitude;
      if (point.latitude > maxLat) maxLat = point.latitude;
      if (point.longitude < minLon) minLon = point.longitude;
      if (point.longitude > maxLon) maxLon = point.longitude;
    }

    // Añadir margen proporcional
    final latMargin = (maxLat - minLat) * 0.1;
    final lonMargin = (maxLon - minLon) * 0.1;
    minLat -= latMargin;
    maxLat += latMargin;
    minLon -= lonMargin;
    maxLon += lonMargin;

    final padding = 20.0;
    final drawWidth = size.width - padding * 2;
    final drawHeight = size.height - padding * 2;

    Offset toPixel(LocationPoint point) {
      final latRange = maxLat - minLat;
      final lonRange = maxLon - minLon;

      final x = lonRange == 0
          ? drawWidth / 2
          : ((point.longitude - minLon) / lonRange) * drawWidth;
      final y = latRange == 0
          ? drawHeight / 2
          : ((maxLat - point.latitude) / latRange) * drawHeight;

      return Offset(x + padding, y + padding);
    }

    // Dibujar sombra de la línea para mejor visibilidad
    final shadowPaint = Paint()
      ..color = Colors.black.withOpacity(0.2)
      ..strokeWidth = 8
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3);

    // Dibujar línea principal con color vibrante
    final linePaint = Paint()
      ..color = const Color(0xFF6366F1)
      ..strokeWidth = 5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final path = Path();
    final shadowPath = Path();
    
    final firstPixel = toPixel(route.points.first);
    path.moveTo(firstPixel.dx, firstPixel.dy);
    shadowPath.moveTo(firstPixel.dx, firstPixel.dy);

    // Dibujar la línea con todos los puntos
    for (int i = 1; i < route.points.length; i++) {
      final pixel = toPixel(route.points[i]);
      path.lineTo(pixel.dx, pixel.dy);
      shadowPath.lineTo(pixel.dx, pixel.dy);
    }

    // Dibujar sombra primero
    canvas.drawPath(shadowPath, shadowPaint);
    // Luego la línea principal
    canvas.drawPath(path, linePaint);

    // Puntos intermedios más pequeños para referencia visual
    if (route.points.length > 2) {
      final pointPaint = Paint()
        ..color = const Color(0xFF6366F1).withOpacity(0.4)
        ..style = PaintingStyle.fill;
      
      for (int i = 1; i < route.points.length - 1; i++) {
        canvas.drawCircle(toPixel(route.points[i]), 3, pointPaint);
      }
    }

    // Punto inicio (verde grande con borde blanco)
    final startBorderPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;
    final startPaint = Paint()
      ..color = Colors.green
      ..style = PaintingStyle.fill;
    canvas.drawCircle(toPixel(route.points.first), 12, startBorderPaint);
    canvas.drawCircle(toPixel(route.points.first), 9, startPaint);

    // Punto final (rojo grande con borde blanco)
    final endBorderPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;
    final endPaint = Paint()
      ..color = Colors.red
      ..style = PaintingStyle.fill;
    canvas.drawCircle(toPixel(route.points.last), 12, endBorderPaint);
    canvas.drawCircle(toPixel(route.points.last), 9, endPaint);
  }

  @override
  bool shouldRepaint(RoutePainter oldDelegate) {
    return oldDelegate.route.points.length != route.points.length;
  }
}
