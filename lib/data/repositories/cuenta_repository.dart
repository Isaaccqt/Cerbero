import '../../services/vault_service.dart';
import '../models/categoria.dart';
import '../models/cuenta.dart';

/// Acceso a las cuentas guardadas en la BBDD cifrada.
/// Solo se puede usar con la bóveda abierta.
class CuentaRepository {
  CuentaRepository(this._vault);

  final VaultService _vault;

  Future<List<Categoria>> categorias() async {
    final filas = await _vault.db.db.query('categoria', orderBy: 'id');
    return filas.map(Categoria.fromMap).toList();
  }

  Future<List<Cuenta>> todas() async {
    final filas = await _vault.db.db.query('cuenta', orderBy: 'servicio COLLATE NOCASE');
    return filas.map(Cuenta.fromMap).toList();
  }

  /// HU2.1: guarda una cuenta nueva.
  /// La contraseña se cifra con AES-256-GCM antes de tocar la BBDD y además
  /// se guarda su huella HMAC para poder detectar repetidas (HU3.2).
  Future<int> anadir({
    required String servicio,
    required String usuario,
    required String password,
    String? url,
    int? categoriaId,
    bool tiene2fa = false,
    String? notas,
  }) async {
    final crypto = _vault.crypto;
    final clave = _vault.clave;
    final ahora = DateTime.now();
    final cuenta = Cuenta(
      servicio: servicio.trim(),
      usuario: usuario.trim(),
      url: _vacioANull(url),
      passwordCifrada: await crypto.cifrar(password, clave),
      passwordHuella: await crypto.huellaPassword(password, clave),
      categoriaId: categoriaId,
      tiene2fa: tiene2fa,
      fechaCambio: ahora,
      notas: _vacioANull(notas),
      creadaEn: ahora,
      actualizadaEn: ahora,
    );
    return _vault.db.db.insert('cuenta', cuenta.toMap());
  }

  String? _vacioANull(String? s) {
    final t = s?.trim();
    return (t == null || t.isEmpty) ? null : t;
  }
}
