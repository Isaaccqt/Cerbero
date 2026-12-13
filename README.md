# Cerbero

Auditor de seguridad personal para Android. Guarda tus cuentas cifradas en el móvil, comprueba si alguna contraseña ha aparecido en filtraciones públicas (Have I Been Pwned, con k-anonimato), detecta contraseñas repetidas o débiles y te da una puntuación de seguridad de 0 a 100 con una lista de qué arreglar primero.

Proyecto 2 del módulo PI2S · 2.º DAM semipresencial · Curso 2026/27
Autor: Isaac Calleja Paredes

## Tecnologías

| Ámbito | Tecnología |
| --- | --- |
| Lenguaje y framework | Dart + Flutter |
| Plataforma | Android (API 26 o superior) |
| Base de datos | SQLite local cifrada con SQLCipher (`sqflite_sqlcipher`) |
| Criptografía | PBKDF2-HMAC-SHA256 + AES-256-GCM (`cryptography`, `cryptography_flutter`) |
| Almacenamiento seguro | `flutter_secure_storage` (Android Keystore) |
| Biometría | `local_auth` |
| Estado | `provider` |
| API externa | Have I Been Pwned – Pwned Passwords (a partir del Sprint 3) |

## Estructura

```
lib/
  core/            tema y colores (sacados del diseño en Figma)
  data/database/   esquema de la BBDD cifrada
  data/models/     modelos (Cuenta, Categoria...)
  services/        criptografía y almacenamiento seguro
  ui/screens/      pantallas
test/              tests unitarios y de widgets
```

## Cómo ejecutarlo

Requisitos: Flutter 3.24 o superior y un móvil o emulador Android (API 26+).

```bash
git clone <url-del-repo>
cd cerbero
flutter pub get
flutter run
```

Generar el APK:

```bash
flutter build apk --release
# build/app/outputs/flutter-apk/app-release.apk
```

Ejecutar los tests:

```bash
flutter test
```

## Planificación (Scrum)

| Sprint | Objetivo |
| --- | --- |
| Sprint 1 | Bóveda segura: contraseña maestra, desbloqueo, huella, autobloqueo y añadir cuentas cifradas |
| Sprint 2 | Gestión completa de cuentas, medidor de fortaleza y generador |
| Sprint 3 | Auditoría (repetidas y filtradas), puntuación y alertas |
| Sprint 4 | Recordatorios, evolución, copia de seguridad y ajustes |

## Uso de IA en el proyecto

Siguiendo lo que pide el enunciado, aquí se indica qué partes se han hecho con ayuda de IA (Claude) y cuáles no:

- **Sprint 1 – base del proyecto (T0):** la estructura inicial, el `pubspec.yaml`, el esquema de la base de datos, el servicio de criptografía, el almacenamiento seguro, el tema y los tests iniciales los generó la IA. Yo los he revisado, ejecutado y subido.
- **Sprint 1 – historias de usuario:** *(completar al terminar cada HU: qué hice yo y qué me ayudó la IA)*
- **Diseño (Figma):** los mockups se generaron con ayuda de la IA a partir de mi análisis del Sprint 0.
