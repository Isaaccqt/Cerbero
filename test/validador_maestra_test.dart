import 'package:cerbero/core/validador_maestra.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('acepta una contraseña que cumple todas las reglas', () {
    expect(ValidadorMaestra.esValida('Cerbero#2026'), isTrue);
  });

  test('rechaza contraseñas cortas o sin variedad', () {
    expect(ValidadorMaestra.esValida('Ab1!'), isFalse); // corta
    expect(ValidadorMaestra.esValida('cerbero#2026'), isFalse); // sin mayúscula
    expect(ValidadorMaestra.esValida('CERBERO#2026'), isFalse); // sin minúscula
    expect(ValidadorMaestra.esValida('Cerbero#abcd'), isFalse); // sin número
    expect(ValidadorMaestra.esValida('Cerbero2026x'), isFalse); // sin símbolo
  });
}
