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
      body: Column(children: [
        const Expanded(
          child: Center(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Icon(Icons.lock_open, size: 56, color: AppColors.estadoBien),
              SizedBox(height: 12),
              Text('Bóveda abierta', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            ]),
          ),
        ),
        // Provisional hasta tener la pantalla de Ajustes (HU5.3).
        const _InterruptorHuella(),
        const SizedBox(height: 24),
      ]),
    );
  }
}

class _InterruptorHuella extends StatelessWidget {
  const _InterruptorHuella();

  @override
  Widget build(BuildContext context) {
    final vault = context.watch<VaultService>();
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Card(
        child: SwitchListTile(
          secondary: const Icon(Icons.fingerprint),
          title: const Text('Desbloquear con huella'),
          value: vault.huellaActiva,
          onChanged: (activar) async {
            if (!activar) return vault.desactivarHuella();
            final error = await vault.activarHuella();
            if (error != null && context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error)));
            }
          },
        ),
      ),
    );
  }
}
