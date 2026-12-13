import 'package:cerbero/core/validadores_cuenta.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('servicio y usuario son obligatorios', () {
    expect(ValidadoresCuenta.servicio(''), isNotNull);
    expect(ValidadoresCuenta.servicio('   '), isNotNull);
    expect(ValidadoresCuenta.servicio('Gmail'), isNull);
    expect(ValidadoresCuenta.usuario(''), isNotNull);
    expect(ValidadoresCuenta.usuario('isaac@mail.com'), isNull);
  });

  test('la contraseña es obligatoria', () {
    expect(ValidadoresCuenta.password(''), isNotNull);
    expect(ValidadoresCuenta.password('x'), isNull);
  });

  test('la web es opcional pero tiene que ser válida', () {
    expect(ValidadoresCuenta.url(''), isNull);
    expect(ValidadoresCuenta.url('netflix.com'), isNull);
    expect(ValidadoresCuenta.url('https://www.gmail.com'), isNull);
    expect(ValidadoresCuenta.url('esto no es una web'), isNotNull);
  });
}
