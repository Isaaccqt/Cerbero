import 'package:flutter/services.dart';
import 'package:local_auth/local_auth.dart';

/// Envoltorio de local_auth para la huella (HU1.3).
class BiometriaService {
  BiometriaService([LocalAuthentication? auth]) : _auth = auth ?? LocalAuthentication();

  final LocalAuthentication _auth;

  /// true si el móvil tiene sensor y al menos una huella registrada.
  Future<bool> disponible() async {
    try {
      if (!await _auth.isDeviceSupported()) return false;
      if (!await _auth.canCheckBiometrics) return false;
      return (await _auth.getAvailableBiometrics()).isNotEmpty;
    } on PlatformException {
      return false;
    }
  }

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
