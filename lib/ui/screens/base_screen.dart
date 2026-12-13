import 'package:flutter/material.dart';

import '../../core/app_theme.dart';

/// Pantalla provisional de la base (T0). En la HU1.1 se sustituye por el
/// flujo real: crear contraseña maestra / desbloquear.
class BaseScreen extends StatelessWidget {
  const BaseScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.lock, size: 56, color: AppColors.primario),
            SizedBox(height: 16),
            Text('Cerbero', style: TextStyle(fontSize: 30, fontWeight: FontWeight.bold)),
            SizedBox(height: 8),
            Text('Base del proyecto lista', style: TextStyle(color: AppColors.textoSecundario)),
          ],
        ),
      ),
    );
  }
}
