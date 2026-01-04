import 'package:local_auth/local_auth.dart';
import 'package:flutter/services.dart';
import '../../domain/entities/auth_result.dart';

/// DataSource para autenticación biométrica usando el plugin local_auth
/// - Usa el plugin oficial de Flutter para biometría
/// - Soporta múltiples plataformas (Android, iOS, etc.)
abstract class BiometricDataSource {
  Future<bool> canAuthenticate();
  Future<AuthResult> authenticate();
}

class BiometricDataSourceImpl implements BiometricDataSource {
  final LocalAuthentication _localAuth = LocalAuthentication();

  @override
  Future<bool> canAuthenticate() async {
    try {
      // Verifica si el dispositivo tiene hardware biométrico
      final bool canAuthenticateWithBiometrics = await _localAuth.canCheckBiometrics;
      // Verifica si el dispositivo puede autenticar (biométrico o PIN/patrón)
      final bool canAuthenticate = canAuthenticateWithBiometrics || await _localAuth.isDeviceSupported();
      
      return canAuthenticate;
    } on PlatformException catch (e) {
      print('Error verificando biometría: ${e.message}');
      return false;
    }
  }

  @override
  Future<AuthResult> authenticate() async {
    try {
      // Intenta autenticar con biometría
      final bool didAuthenticate = await _localAuth.authenticate(
        localizedReason: 'Por favor, autentícate para acceder a la app',
        options: const AuthenticationOptions(
          stickyAuth: true,
          biometricOnly: false, // Permite también PIN/patrón como fallback
        ),
      );

      return AuthResult(
        success: didAuthenticate,
        message: didAuthenticate 
            ? 'Autenticación exitosa' 
            : 'Autenticación cancelada o fallida',
      );
    } on PlatformException catch (e) {
      return AuthResult(
        success: false,
        message: 'Error: ${e.message ?? "Error desconocido"}',
      );
    }
  }
}
