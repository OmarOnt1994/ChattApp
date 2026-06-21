import 'package:local_auth/local_auth.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class BiometricService {
  final LocalAuthentication _localAuth = LocalAuthentication();
  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();

  // 1. Verificar si el dispositivo soporta y tiene huellas registradas
  Future<bool> isBiometricAvailable() async {
    try {
      final isSupported = await _localAuth.isDeviceSupported();
      if (!isSupported) return false;
      final canCheck = await _localAuth.canCheckBiometrics;
      if (!canCheck) return false;
      final availableBiometrics = await _localAuth.getAvailableBiometrics();
      return availableBiometrics.isNotEmpty;
    } catch (e) {
      return false;
    }
  }

  // 2. Iniciar la autenticación biométrica
  Future<bool> authenticateWithBiometrics() async {
    try {
      return await _localAuth.authenticate(
        localizedReason: 'Verifica tu identidad para iniciar sesión',
        options: const AuthenticationOptions(
          stickyAuth: true,
          biometricOnly: true,
        ),
      );
    } catch (e) {
      return false;
    }
  }

  // 3. Guardar credenciales de forma segura
  Future<void> saveCredentials(String email, String password) async {
    await _secureStorage.write(key: 'user_email', value: email);
    await _secureStorage.write(key: 'user_password', value: password);
  }

  // 4. Obtener credenciales guardadas
  Future<Map<String, String?>> getCredentials() async {
    final email = await _secureStorage.read(key: 'user_email');
    final password = await _secureStorage.read(key: 'user_password');
    return {'email': email, 'password': password};
  }

  // 5. Eliminar credenciales guardadas
  Future<void> clearCredentials() async {
    await _secureStorage.delete(key: 'user_email');
    await _secureStorage.delete(key: 'user_password');
  }

 // 6. Verificar si hay credenciales guardadas
Future<bool> hasSavedCredentials() async {
  final email = await _secureStorage.read(key: 'user_email');
  final password = await _secureStorage.read(key: 'user_password');
  
  // ✅ Prints para depuración
  print('📧 Email guardado: $email');
  print('🔑 Password guardado: ${password != null ? '✅' : '❌'}');
  
  return email != null && password != null;
}
}