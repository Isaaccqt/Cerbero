import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/app_theme.dart';
import '../../services/vault_service.dart';

/// Pantalla provisional con la bóveda abierta. En la HU2.1 aquí irá la lista de cuentas.
class InicioScreen extends StatelessWidget {
  const InicioScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Cerbero'),
        actions: [
          IconButton(
            tooltip: 'Bloquear',
            icon: const Icon(Icons.lock),
            onPressed: () => context.read<VaultService>().bloquear(),
          ),
        ],
      ),
      body: const Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Icon(Icons.lock_open, size: 56, color: AppColors.estadoBien),
          SizedBox(height: 12),
          Text('Bóveda abierta', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
        ]),
      ),
    );
  }
}
