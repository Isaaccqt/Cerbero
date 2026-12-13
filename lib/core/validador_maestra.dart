/// Reglas que tiene que cumplir la contraseña maestra (HU1.1).
class ReglaMaestra {
  const ReglaMaestra(this.texto, this.cumple);
  final String texto;
  final bool Function(String) cumple;
}

class ValidadorMaestra {
  static const longitudMinima = 10;

  static final reglas = <ReglaMaestra>[
    ReglaMaestra('Al menos $longitudMinima caracteres', (s) => s.length >= longitudMinima),
    ReglaMaestra('Una letra minúscula', (s) => RegExp(r'[a-zñ]').hasMatch(s)),
    ReglaMaestra('Una letra mayúscula', (s) => RegExp(r'[A-ZÑ]').hasMatch(s)),
    ReglaMaestra('Un número', (s) => RegExp(r'\d').hasMatch(s)),
    ReglaMaestra('Un símbolo (!, ?, #, ...)', (s) => RegExp(r'[^a-zA-ZñÑ0-9\s]').hasMatch(s)),
  ];

  static bool esValida(String s) => reglas.every((r) => r.cumple(s));
}
