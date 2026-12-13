import 'package:cryptography_flutter/cryptography_flutter.dart';
import 'package:flutter/material.dart';

import 'app.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  // Usa las implementaciones nativas de Android para PBKDF2/AES (mucho más rápidas).
  FlutterCryptography.enable();
  runApp(const CerberoApp());
}
