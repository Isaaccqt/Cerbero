/// Una cuenta guardada en la bóveda. La contraseña siempre va cifrada:
/// [passwordCifrada] es AES-GCM en base64 y [passwordHuella] un HMAC
/// para detectar contraseñas repetidas.
class Cuenta {
  const Cuenta({
    this.id,
    required this.servicio,
    this.url,
    required this.usuario,
    required this.passwordCifrada,
    required this.passwordHuella,
    this.categoriaId,
    this.tiene2fa = false,
    required this.fechaCambio,
    this.notas,
    required this.creadaEn,
    required this.actualizadaEn,
  });

  final int? id;
  final String servicio;
  final String? url;
  final String usuario;
  final String passwordCifrada;
  final String passwordHuella;
  final int? categoriaId;
  final bool tiene2fa;
  final DateTime fechaCambio;
  final String? notas;
  final DateTime creadaEn;
  final DateTime actualizadaEn;

  factory Cuenta.fromMap(Map<String, Object?> m) => Cuenta(
        id: m['id'] as int,
        servicio: m['servicio'] as String,
        url: m['url'] as String?,
        usuario: m['usuario'] as String,
        passwordCifrada: m['password_cifrada'] as String,
        passwordHuella: m['password_huella'] as String,
        categoriaId: m['categoria_id'] as int?,
        tiene2fa: (m['tiene_2fa'] as int) == 1,
        fechaCambio: DateTime.parse(m['fecha_cambio'] as String),
        notas: m['notas'] as String?,
        creadaEn: DateTime.parse(m['creada_en'] as String),
        actualizadaEn: DateTime.parse(m['actualizada_en'] as String),
      );

  Map<String, Object?> toMap() => {
        if (id != null) 'id': id,
        'servicio': servicio,
        'url': url,
        'usuario': usuario,
        'password_cifrada': passwordCifrada,
        'password_huella': passwordHuella,
        'categoria_id': categoriaId,
        'tiene_2fa': tiene2fa ? 1 : 0,
        'fecha_cambio': fechaCambio.toIso8601String(),
        'notas': notas,
        'creada_en': creadaEn.toIso8601String(),
        'actualizada_en': actualizadaEn.toIso8601String(),
      };
}
