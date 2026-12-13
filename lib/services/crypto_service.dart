import 'dart:convert';
import 'dart:math';

import 'package:cryptography/cryptography.dart';

/// Todo lo relacionado con criptografía de la app:
/// - PBKDF2 para sacar una clave de 256 bits a partir de la contraseña maestra.
/// - AES-256-GCM para cifrar las contraseñas de las cuentas.
/// - HMAC-SHA256 para tener una "huella" de cada contraseña y detectar
///   repetidas sin tener que descifrarlas (se usará en la HU3.2).
class CryptoService {
  CryptoService({this.iteraciones = 150000});

  /// Iteraciones de PBKDF2. Cuantas más, más cuesta un ataque de fuerza bruta.
  final int iteraciones;

  static const _textoVerificador = 'cerbero-ok';
  final _aes = AesGcm.with256bits();
  final _hmac = Hmac.sha256();

  List<int> bytesAleatorios(int n) {
    final r = Random.secure();
    return List<int>.generate(n, (_) => r.nextInt(256));
  }

  Future<SecretKey> derivarClave(String password, List<int> sal) {
    final pbkdf2 = Pbkdf2(
      macAlgorithm: Hmac.sha256(),
      iterations: iteraciones,
      bits: 256,
    );
    return pbkdf2.deriveKeyFromPassword(password: password, nonce: sal);
  }

  /// Devuelve nonce + texto cifrado + MAC en base64.
  Future<String> cifrar(String textoPlano, SecretKey clave) async {
    final caja = await _aes.encrypt(utf8.encode(textoPlano), secretKey: clave);
    return base64Encode(caja.concatenation());
  }

  /// Lanza [SecretBoxAuthenticationError] si la clave no es la correcta.
  Future<String> descifrar(String cifradoB64, SecretKey clave) async {
    final caja = SecretBox.fromConcatenation(
      base64Decode(cifradoB64),
      nonceLength: _aes.nonceLength,
      macLength: _aes.macAlgorithm.macLength,
    );
    final claro = await _aes.decrypt(caja, secretKey: clave);
    return utf8.decode(claro);
  }

  /// Verificador: un texto fijo cifrado con la clave. Si al descifrarlo
  /// sale bien, la contraseña maestra era correcta. Así nunca se guarda
  /// la contraseña ni la clave.
  Future<String> crearVerificador(SecretKey clave) =>
      cifrar(_textoVerificador, clave);

  Future<bool> comprobarVerificador(String verificador, SecretKey clave) async {
    try {
      return await descifrar(verificador, clave) == _textoVerificador;
    } on SecretBoxAuthenticationError {
      return false;
    }
  }

  Future<String> huellaPassword(String password, SecretKey clave) async {
    final mac = await _hmac.calculateMac(utf8.encode(password), secretKey: clave);
    return _hex(mac.bytes);
  }

  Future<String> claveEnHex(SecretKey clave) async =>
      _hex(await clave.extractBytes());

  SecretKey claveDesdeHex(String hex) {
    final bytes = <int>[];
    for (var i = 0; i < hex.length; i += 2) {
      bytes.add(int.parse(hex.substring(i, i + 2), radix: 16));
    }
    return SecretKey(bytes);
  }

  String _hex(List<int> bytes) =>
      bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
}
