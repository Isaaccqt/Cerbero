import 'package:path/path.dart' as p;
import 'package:sqflite_sqlcipher/sqflite.dart';

/// Base de datos local cifrada con SQLCipher.
/// La contraseña de la BBDD es la clave derivada de la contraseña maestra,
/// así que sin la maestra el fichero no se puede abrir.
class AppDatabase {
  AppDatabase._(this.db);

  final Database db;

  static const nombreFichero = 'cerbero.db';
  static const version = 1;

  static Future<AppDatabase> abrir(String claveHex) async {
    final ruta = p.join(await getDatabasesPath(), nombreFichero);
    final db = await openDatabase(
      ruta,
      password: claveHex,
      version: version,
      onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
      onCreate: _crearEsquema,
    );
    return AppDatabase._(db);
  }

  static Future<void> borrarFichero() async {
    final ruta = p.join(await getDatabasesPath(), nombreFichero);
    await deleteDatabase(ruta);
  }

  Future<void> cerrar() => db.close();

  static Future<void> _crearEsquema(Database db, int version) async {
    final batch = db.batch();

    batch.execute('''
      CREATE TABLE categoria (
        id      INTEGER PRIMARY KEY AUTOINCREMENT,
        nombre  TEXT NOT NULL UNIQUE,
        icono   TEXT NOT NULL,
        color   INTEGER NOT NULL
      )''');

    batch.execute('''
      CREATE TABLE cuenta (
        id                INTEGER PRIMARY KEY AUTOINCREMENT,
        servicio          TEXT NOT NULL,
        url               TEXT,
        usuario           TEXT NOT NULL,
        password_cifrada  TEXT NOT NULL,
        password_huella   TEXT NOT NULL,
        categoria_id      INTEGER REFERENCES categoria(id) ON DELETE SET NULL,
        tiene_2fa         INTEGER NOT NULL DEFAULT 0,
        fecha_cambio      TEXT NOT NULL,
        notas             TEXT,
        creada_en         TEXT NOT NULL,
        actualizada_en    TEXT NOT NULL
      )''');
    batch.execute('CREATE INDEX idx_cuenta_huella ON cuenta(password_huella)');

    batch.execute('''
      CREATE TABLE auditoria (
        id            INTEGER PRIMARY KEY AUTOINCREMENT,
        fecha         TEXT NOT NULL,
        puntuacion    INTEGER NOT NULL,
        filtradas     INTEGER NOT NULL DEFAULT 0,
        reutilizadas  INTEGER NOT NULL DEFAULT 0,
        debiles       INTEGER NOT NULL DEFAULT 0
      )''');

    batch.execute('''
      CREATE TABLE alerta (
        id            INTEGER PRIMARY KEY AUTOINCREMENT,
        auditoria_id  INTEGER NOT NULL REFERENCES auditoria(id) ON DELETE CASCADE,
        cuenta_id     INTEGER NOT NULL REFERENCES cuenta(id) ON DELETE CASCADE,
        tipo          TEXT NOT NULL CHECK (tipo IN ('filtrada','reutilizada','debil','sin_2fa','antigua')),
        prioridad     INTEGER NOT NULL,
        estado        TEXT NOT NULL DEFAULT 'pendiente' CHECK (estado IN ('pendiente','resuelta'))
      )''');

    batch.execute('''
      CREATE TABLE recordatorio (
        id                INTEGER PRIMARY KEY AUTOINCREMENT,
        cuenta_id         INTEGER NOT NULL REFERENCES cuenta(id) ON DELETE CASCADE,
        fecha_prevista    TEXT NOT NULL,
        frecuencia_meses  INTEGER NOT NULL DEFAULT 6
      )''');

    // Ajustes del usuario (tiempo de bloqueo, huella activada, tema...).
    batch.execute('''
      CREATE TABLE ajuste (
        clave  TEXT PRIMARY KEY,
        valor  TEXT NOT NULL
      )''');

    // Datos iniciales
    const categorias = [
      ('Redes', 'people', 0xFF3451D1),
      ('Banca', 'account_balance', 0xFF2E9E5B),
      ('Trabajo', 'work', 0xFF8E44AD),
      ('Estudios', 'school', 0xFFE0A018),
      ('Ocio', 'sports_esports', 0xFFD64545),
      ('Otros', 'folder', 0xFF5E6172),
    ];
    for (final (nombre, icono, color) in categorias) {
      batch.insert('categoria', {'nombre': nombre, 'icono': icono, 'color': color});
    }
    batch.insert('ajuste', {'clave': 'minutos_bloqueo', 'valor': '2'});
    batch.insert('ajuste', {'clave': 'huella_activa', 'valor': '0'});

    await batch.commit(noResult: true);
  }
}
