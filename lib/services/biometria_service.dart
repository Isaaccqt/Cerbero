import 'package:flutter/services.dart';
import 'package:local_auth/local_auth.dart';

/// Envoltorio de local_auth para la huella (HU1.3).
class BiometriaService {
  BiometriaService([LocalAuthentication? auth]) : _auth = auth ?? LocalAuthentication();

  final LocalAuthentication _auth;

  /// null si se puede usar la huella; si no, el motivo para mostrarlo al usuario.
  Future<String?> motivoNoDisponible() async {
    try {
      if (!await _auth.isDeviceSupported()) {
        return 'Este móvil no tiene bloqueo de pantalla seguro (PIN, patrón o contraseña)';
      }
      if (!await _auth.canCheckBiometrics) {
        return 'Este móvil no tiene sensor de huella';
      }
      if ((await _auth.getAvailableBiometrics()).isEmpty) {
        return 'No hay ninguna huella registrada en los ajustes del móvil';
      }
      return null;
    } on PlatformException catch (e) {
      return 'Error al comprobar la huella: ${e.message ?? e.code}';
    }
  }

  Future<bool> disponible() async => await motivoNoDisponible() == null;

  /// Muestra el diálogo del sistema. Devuelve true si la huella es válida.
  Future<bool> autenticar(String motivo) async {
    try {
      return await _auth.authenticate(
        localizedReason: motivo,
        options: const AuthenticationOptions(biometricOnly: true, stickyAuth: true),
      );
    } on PlatformException {
      return false;
    }
  }
}
