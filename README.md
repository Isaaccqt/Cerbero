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

## Descargar la app

La última versión compilada (APK) está en la sección **Releases** del repositorio.
Para instalarla en un móvil Android hay que permitir la instalación desde fuentes desconocidas.

## Estado del Sprint 1

| HU | Descripción | Estado |
| --- | --- | --- |
| T0 | Estructura del proyecto, BBDD cifrada y servicio de criptografía | Hecha |
| HU1.1 | Crear contraseña maestra | Hecha |
| HU1.2 | Desbloquear con la contraseña maestra (con límite de intentos) | Hecha |
| HU1.3 | Desbloquear con huella | Hecha |
| HU1.4 | Autobloqueo por inactividad y al pasar a segundo plano | Hecha |
| HU2.1 | Añadir cuenta con contraseña cifrada | Hecha |

Nota: el primer commit incluye la T0, la HU1.1 y la HU1.2 juntas; a partir de ahí hay un commit por HU.

## Uso de IA en el proyecto

Siguiendo lo que pide el enunciado, aquí se indica qué partes se han hecho con ayuda de IA (Claude) y cuáles no:

- **Sprint 1 – código:** la estructura del proyecto, el esquema de la BBDD, la criptografía y el código de las HU1.1, HU1.2, HU1.3, HU1.4 y HU2.1 los generó la IA, HU a HU, explicándome cómo funcionaba cada parte.
- **Sprint 1 – lo que hice yo:** configurar el entorno y el emulador, ejecutar y probar cada HU en el emulador, detectar y resolver los problemas que surgieron (por ejemplo, la huella no funcionaba porque el emulador no tenía ninguna registrada), hacer los commits y subirlos a GitHub.
- **Diseño (Figma):** los mockups se generaron con ayuda de la IA a partir de mi análisis del Sprint 0.
