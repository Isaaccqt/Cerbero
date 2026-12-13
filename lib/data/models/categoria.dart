class Categoria {
  const Categoria({this.id, required this.nombre, required this.icono, required this.color});

  final int? id;
  final String nombre;
  final String icono;
  final int color;

  factory Categoria.fromMap(Map<String, Object?> m) => Categoria(
        id: m['id'] as int,
        nombre: m['nombre'] as String,
        icono: m['icono'] as String,
        color: m['color'] as int,
      );

  Map<String, Object?> toMap() => {
        if (id != null) 'id': id,
        'nombre': nombre,
        'icono': icono,
        'color': color,
      };
}
