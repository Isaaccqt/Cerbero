import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Envoltorio de flutter_secure_storage (en Android va al Keystore).
/// Aquí NO se guarda nunca la contraseña maestra.
class SecureStore {
  SecureStore([FlutterSecureStorage? storage])
      : _s = storage ??
            const FlutterSecureStorage(
              aOptions: AndroidOptions(encryptedSharedPreferences: true),
            );

  final FlutterSecureStorage _s;

  static const _kSal = 'sal';
  static const _kVerificador = 'verificador';
  static const _kClaveHuella = 'clave_huella';

  Future<bool> hayBoveda() async => await _s.read(key: _kVerificador) != null;

  Future<List<int>?> leerSal() async {
    final v = await _s.read(key: _kSal);
    return v == null ? null : base64Decode(v);
  }

  Future<void> guardarSal(List<int> sal) =>
      _s.write(key: _kSal, value: base64Encode(sal));

  Future<String?> leerVerificador() => _s.read(key: _kVerificador);
  Future<void> guardarVerificador(String v) =>
      _s.write(key: _kVerificador, value: v);

  /// Copia de la clave derivada para poder desbloquear con huella (HU1.3).
  Future<String?> leerClaveHuella() => _s.read(key: _kClaveHuella);
  Future<void> guardarClaveHuella(String claveHex) =>
      _s.write(key: _kClaveHuella, value: claveHex);
  Future<void> borrarClaveHuella() => _s.delete(key: _kClaveHuella);

  Future<void> borrarTodo() => _s.deleteAll();
}
