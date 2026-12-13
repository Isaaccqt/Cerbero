import 'package:cryptography/cryptography.dart';
import 'package:flutter/foundation.dart';

import '../data/database/app_database.dart';
import 'crypto_service.dart';
import 'secure_store.dart';

enum EstadoBoveda { cargando, sinCrear, bloqueada, desbloqueada }

/// Controla el estado de la bóveda: si existe, si está bloqueada o abierta,
/// y guarda en memoria la clave y la conexión a la BBDD mientras está abierta.
class VaultService extends ChangeNotifier {
  VaultService({CryptoService? crypto, SecureStore? store})
      : crypto = crypto ?? CryptoService(),
        store = store ?? SecureStore();

  final CryptoService crypto;
  final SecureStore store;

  EstadoBoveda _estado = EstadoBoveda.cargando;
  EstadoBoveda get estado => _estado;

  SecretKey? _clave;
  AppDatabase? _db;

  /// Solo disponible con la bóveda abierta.
  SecretKey get clave => _clave ?? (throw StateError('Bóveda bloqueada'));
  AppDatabase get db => _db ?? (throw StateError('Bóveda bloqueada'));

  Future<void> iniciar() async {
    _estado = await store.hayBoveda() ? EstadoBoveda.bloqueada : EstadoBoveda.sinCrear;
    notifyListeners();
  }

  /// HU1.1: crea la bóveda a partir de la contraseña maestra.
  /// 1. Genera una sal aleatoria de 16 bytes.
  /// 2. Deriva la clave de 256 bits con PBKDF2 (contraseña + sal).
  /// 3. Crea la BBDD cifrada usando esa clave.
  /// 4. Guarda la sal y el verificador en el Keystore (la contraseña, nunca).
  Future<void> crearBoveda(String password) async {
    final sal = crypto.bytesAleatorios(16);
    final clave = await crypto.derivarClave(password, sal);

    // Por si quedara una BBDD de una instalación anterior.
    await AppDatabase.borrarFichero();
    final db = await AppDatabase.abrir(await crypto.claveEnHex(clave));

    await store.guardarSal(sal);
    await store.guardarVerificador(await crypto.crearVerificador(clave));

    _clave = clave;
    _db = db;
    _estado = EstadoBoveda.desbloqueada;
    notifyListeners();
  }

  // ---------------------------------------------------------------- HU1.2

  static const maxIntentos = 5;
  static const esperaTrasFallos = Duration(seconds: 30);

  int _fallos = 0;
  DateTime? _bloqueadoHasta;

  /// Segundos que quedan de espera tras varios fallos seguidos (0 si no hay).
  int get segundosEspera {
    final hasta = _bloqueadoHasta;
    if (hasta == null) return 0;
    final s = hasta.difference(DateTime.now()).inSeconds;
    return s > 0 ? s + 1 : 0;
  }

  /// HU1.2: desbloquea con la contraseña maestra.
  /// Vuelve a derivar la clave con la misma sal y comprueba el verificador.
  /// Devuelve false si la contraseña no es correcta.
  Future<bool> desbloquear(String password) async {
    if (segundosEspera > 0) return false;

    final sal = await store.leerSal();
    final verificador = await store.leerVerificador();
    if (sal == null || verificador == null) {
      _estado = EstadoBoveda.sinCrear;
      notifyListeners();
      return false;
    }

    final clave = await crypto.derivarClave(password, sal);
    if (!await crypto.comprobarVerificador(verificador, clave)) {
      _fallos++;
      if (_fallos >= maxIntentos) {
        _bloqueadoHasta = DateTime.now().add(esperaTrasFallos);
        _fallos = 0;
      }
      notifyListeners();
      return false;
    }

    await _abrir(clave);
    return true;
  }

  Future<void> _abrir(SecretKey clave) async {
    _db = await AppDatabase.abrir(await crypto.claveEnHex(clave));
    _clave = clave;
    _fallos = 0;
    _bloqueadoHasta = null;
    _estado = EstadoBoveda.desbloqueada;
    notifyListeners();
  }

  /// Cierra la BBDD y borra la clave de memoria.
  Future<void> bloquear() async {
    if (_estado != EstadoBoveda.desbloqueada) return;
    await _db?.cerrar();
    _db = null;
    _clave = null;
    _estado = EstadoBoveda.bloqueada;
    notifyListeners();
  }
}
