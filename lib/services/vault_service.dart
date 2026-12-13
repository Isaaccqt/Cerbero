import 'package:cryptography/cryptography.dart';
import 'package:flutter/foundation.dart';

import '../data/database/app_database.dart';
import 'biometria_service.dart';
import 'crypto_service.dart';
import 'secure_store.dart';

enum EstadoBoveda { cargando, sinCrear, bloqueada, desbloqueada }

/// Controla el estado de la bóveda: si existe, si está bloqueada o abierta,
/// y guarda en memoria la clave y la conexión a la BBDD mientras está abierta.
class VaultService extends ChangeNotifier {
  VaultService({CryptoService? crypto, SecureStore? store, BiometriaService? biometria})
      : crypto = crypto ?? CryptoService(),
        store = store ?? SecureStore(),
        biometria = biometria ?? BiometriaService();

  final CryptoService crypto;
  final SecureStore store;
  final BiometriaService biometria;

  EstadoBoveda _estado = EstadoBoveda.cargando;
  EstadoBoveda get estado => _estado;

  SecretKey? _clave;
  AppDatabase? _db;

  /// Solo disponible con la bóveda abierta.
  SecretKey get clave => _clave ?? (throw StateError('Bóveda bloqueada'));
  AppDatabase get db => _db ?? (throw StateError('Bóveda bloqueada'));

  Future<void> iniciar() async {
    _estado = await store.hayBoveda() ? EstadoBoveda.bloqueada : EstadoBoveda.sinCrear;
    _huellaActiva = await store.leerClaveHuella() != null;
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

    await store.guardarSal(sal);
    await store.guardarVerificador(await crypto.crearVerificador(clave));
    await store.borrarClaveHuella();
    _huellaActiva = false;

    // Abre (y crea) la BBDD cifrada con esa clave.
    await _abrir(clave);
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
    _minutosBloqueo = await _leerMinutosBloqueo();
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

  // ---------------------------------------------------------------- HU1.3

  bool _huellaActiva = false;
  bool get huellaActiva => _huellaActiva;

  /// Activa el desbloqueo con huella. Pide la huella una vez para confirmar
  /// y guarda una copia de la clave derivada en el Keystore de Android.
  /// Devuelve un mensaje de error o null si ha ido bien.
  Future<String?> activarHuella() async {
    final motivo = await biometria.motivoNoDisponible();
    if (motivo != null) return motivo;
    // Mientras sale el diálogo del sistema no se debe bloquear la bóveda.
    _dialogoSistemaAbierto = true;
    final ok = await biometria
        .autenticar('Confirma tu huella para activarla en Cerbero')
        .whenComplete(() => _dialogoSistemaAbierto = false);
    if (!ok) return 'No se ha podido verificar la huella';
    if (_estado != EstadoBoveda.desbloqueada) return 'La bóveda se ha bloqueado';
    await store.guardarClaveHuella(await crypto.claveEnHex(clave));
    _huellaActiva = true;
    notifyListeners();
    return null;
  }

  Future<void> desactivarHuella() async {
    await store.borrarClaveHuella();
    _huellaActiva = false;
    notifyListeners();
  }

  /// HU1.3: desbloquea con la huella. Si la huella es válida se recupera
  /// la clave del Keystore y se comprueba con el verificador por si acaso.
  Future<bool> desbloquearConHuella() async {
    if (!_huellaActiva) return false;
    if (!await biometria.autenticar('Desbloquea tu bóveda')) return false;

    final hex = await store.leerClaveHuella();
    final verificador = await store.leerVerificador();
    if (hex == null || verificador == null) return false;

    final clave = crypto.claveDesdeHex(hex);
    if (!await crypto.comprobarVerificador(verificador, clave)) {
      // La clave guardada ya no vale: se desactiva la huella.
      await desactivarHuella();
      return false;
    }
    await _abrir(clave);
    return true;
  }

  // ---------------------------------------------------------------- HU1.4

  int _minutosBloqueo = 2;

  /// Minutos sin tocar la app tras los que se bloquea sola.
  int get minutosBloqueo => _minutosBloqueo;

  bool _dialogoSistemaAbierto = false;

  /// true mientras se muestra un diálogo del sistema (huella), para que
  /// el autobloqueo no lo confunda con que la app ha pasado a segundo plano.
  bool get dialogoSistemaAbierto => _dialogoSistemaAbierto;

  Future<int> _leerMinutosBloqueo() async {
    final filas = await db.db.query('ajuste',
        columns: ['valor'], where: 'clave = ?', whereArgs: ['minutos_bloqueo']);
    if (filas.isEmpty) return 2;
    return int.tryParse(filas.first['valor'] as String) ?? 2;
  }
}
