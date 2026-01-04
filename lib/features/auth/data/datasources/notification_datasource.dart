import 'package:flutter_local_notifications/flutter_local_notifications.dart';

abstract class NotificationDataSource {
  Future<void> showNotification(String title, String body);
  Future<void> initialize();
}

class NotificationDataSourceImpl implements NotificationDataSource {
  final FlutterLocalNotificationsPlugin _notificationsPlugin =
      FlutterLocalNotificationsPlugin();
  
  bool _isInitialized = false;

  @override
  Future<void> initialize() async {
    if (_isInitialized) return;
    
    // Configuración para Android
    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    
    // Configuración para iOS
    const DarwinInitializationSettings initializationSettingsDarwin =
        DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );
    
    // Configuración general
    const InitializationSettings initializationSettings =
        InitializationSettings(
      android: initializationSettingsAndroid,
      iOS: initializationSettingsDarwin,
    );
    
    await _notificationsPlugin.initialize(
      initializationSettings,
      onDidReceiveNotificationResponse: (NotificationResponse response) {
        // Manejar cuando el usuario toca la notificación
        print('Notificación tocada: ${response.payload}');
      },
    );
    
    // Solicitar permisos en Android 13+
    final androidPlugin = _notificationsPlugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    if (androidPlugin != null) {
      await androidPlugin.requestNotificationsPermission();
    }
    
    _isInitialized = true;
  }

  @override
  Future<void> showNotification(String title, String body) async {
    // Asegurar que esté inicializado
    if (!_isInitialized) {
      await initialize();
    }
    
    try {
      // Configuración del canal de notificación para Android
      const AndroidNotificationDetails androidDetails =
          AndroidNotificationDetails(
        'fitness_goal_channel',
        'Metas Fitness',
        channelDescription: 'Notificaciones de metas de fitness alcanzadas',
        importance: Importance.high,
        priority: Priority.high,
        icon: '@mipmap/ic_launcher',
      );
      
      // Configuración para iOS
      const DarwinNotificationDetails iosDetails = DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
      );
      
      const NotificationDetails notificationDetails = NotificationDetails(
        android: androidDetails,
        iOS: iosDetails,
      );
      
      // Mostrar la notificación
      await _notificationsPlugin.show(
        0, // ID de la notificación
        title,
        body,
        notificationDetails,
      );
    } catch (e) {
      print('Error mostrando notificación: $e');
    }
  }
}
