/// Validaciones del formulario de nueva cuenta (HU2.1).
class ValidadoresCuenta {
  static String? servicio(String? v) {
    final t = v?.trim() ?? '';
    if (t.isEmpty) return 'Indica el servicio (por ejemplo, Gmail)';
    if (t.length > 60) return 'Máximo 60 caracteres';
    return null;
  }

  static String? usuario(String? v) {
    final t = v?.trim() ?? '';
    if (t.isEmpty) return 'Indica el usuario o email';
    if (t.length > 120) return 'Máximo 120 caracteres';
    return null;
  }

  static String? password(String? v) {
    if (v == null || v.isEmpty) return 'Escribe la contraseña';
    if (v.length > 256) return 'Máximo 256 caracteres';
    return null;
  }

  /// Opcional. Si se escribe, tiene que parecer una dirección web.
  static String? url(String? v) {
    final t = v?.trim() ?? '';
    if (t.isEmpty) return null;
    final uri = Uri.tryParse(t.contains('://') ? t : 'https://$t');
    if (uri == null || !uri.host.contains('.') || uri.host.contains(' ')) {
      return 'No parece una dirección web válida';
    }
    return null;
  }
}
