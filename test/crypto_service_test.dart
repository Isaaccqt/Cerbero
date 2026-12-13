import 'package:cerbero/services/crypto_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  // Pocas iteraciones para que el test vaya rápido.
  final crypto = CryptoService(iteraciones: 1000);

  test('cifrar y descifrar devuelve el texto original', () async {
    final clave = await crypto.derivarClave('maestra123', crypto.bytesAleatorios(16));
    final cifrado = await crypto.cifrar('miPassword!', clave);
    expect(cifrado, isNot(contains('miPassword')));
    expect(await crypto.descifrar(cifrado, clave), 'miPassword!');
  });

  test('el verificador solo vale con la contraseña correcta', () async {
    final sal = crypto.bytesAleatorios(16);
    final buena = await crypto.derivarClave('correcta', sal);
    final mala = await crypto.derivarClave('incorrecta', sal);
    final verificador = await crypto.crearVerificador(buena);
    expect(await crypto.comprobarVerificador(verificador, buena), isTrue);
    expect(await crypto.comprobarVerificador(verificador, mala), isFalse);
  });

  test('misma contraseña da la misma huella', () async {
    final clave = await crypto.derivarClave('x', crypto.bytesAleatorios(16));
    expect(await crypto.huellaPassword('abc', clave), await crypto.huellaPassword('abc', clave));
    expect(await crypto.huellaPassword('abc', clave), isNot(await crypto.huellaPassword('abd', clave)));
  });

  test('la clave se pasa a hex y vuelve igual', () async {
    final clave = await crypto.derivarClave('x', crypto.bytesAleatorios(16));
    final hex = await crypto.claveEnHex(clave);
    expect(hex.length, 64);
    expect(await crypto.claveDesdeHex(hex).extractBytes(), await clave.extractBytes());
  });
}
