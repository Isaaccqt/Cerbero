import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/app_theme.dart';
import '../../services/vault_service.dart';
import '../widgets/campo_password.dart';

/// HU1.2: pantalla "1 · Desbloqueo" del diseño en Figma.
class DesbloqueoScreen extends StatefulWidget {
  const DesbloqueoScreen({super.key});

  @override
  State<DesbloqueoScreen> createState() => _DesbloqueoScreenState();
}

class _DesbloqueoScreenState extends State<DesbloqueoScreen> {
  final _pass = TextEditingController();
  bool _comprobando = false;
  String? _error;
  Timer? _cuentaAtras;

  @override
  void initState() {
    super.initState();
    // Si la huella está activada, se pide nada más abrir la pantalla.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && context.read<VaultService>().huellaActiva) _usarHuella();
    });
  }

  Future<void> _usarHuella() async {
    final ok = await context.read<VaultService>().desbloquearConHuella();
    if (!mounted || ok) return;
    setState(() => _error = 'No se ha podido desbloquear con la huella');
  }

  @override
  void dispose() {
    _pass.dispose();
    _cuentaAtras?.cancel();
    super.dispose();
  }

  Future<void> _desbloquear() async {
    final vault = context.read<VaultService>();
    if (_pass.text.isEmpty || vault.segundosEspera > 0) return;
    setState(() {
      _comprobando = true;
      _error = null;
    });
    final ok = await vault.desbloquear(_pass.text);
    if (!mounted || ok) return;
    _pass.clear();
    setState(() {
      _comprobando = false;
      _error = 'Contraseña incorrecta';
    });
    _empezarCuentaAtrasSiHace(vault);
  }

  void _empezarCuentaAtrasSiHace(VaultService vault) {
    if (vault.segundosEspera == 0) return;
    _cuentaAtras?.cancel();
    _cuentaAtras = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return t.cancel();
      setState(() {});
      if (vault.segundosEspera == 0) t.cancel();
    });
  }

  @override
  Widget build(BuildContext context) {
    final vault = context.watch<VaultService>();
    final espera = vault.segundosEspera;
    final bloqueadoPorFallos = espera > 0;
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Column(
            children: [
              const SizedBox(height: 96),
              const CircleAvatar(
                radius: 44,
                backgroundColor: AppColors.primarioContenedor,
                child: Icon(Icons.lock, size: 40, color: AppColors.primario),
              ),
              const SizedBox(height: 16),
              const Text('Cerbero', style: TextStyle(fontSize: 30, fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              const Text('Tu bóveda está bloqueada',
                  style: TextStyle(fontSize: 15, color: AppColors.textoSecundario)),
              const SizedBox(height: 40),
              CampoPassword(
                controller: _pass,
                etiqueta: 'Contraseña maestra',
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => _desbloquear(),
              ),
              if (_error != null || bloqueadoPorFallos) ...[
                const SizedBox(height: 8),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    bloqueadoPorFallos
                        ? 'Demasiados intentos. Espera $espera s.'
                        : _error!,
                    style: const TextStyle(color: AppColors.estadoPeligro),
                  ),
                ),
              ],
              const SizedBox(height: 16),
              FilledButton(
                onPressed: _comprobando || bloqueadoPorFallos ? null : _desbloquear,
                child: _comprobando
                    ? const SizedBox(
                        height: 22, width: 22, child: CircularProgressIndicator(strokeWidth: 2.5))
                    : const Text('Desbloquear'),
              ),
              if (vault.huellaActiva) ...[
                const SizedBox(height: 12),
                TextButton.icon(
                  onPressed: _comprobando ? null : _usarHuella,
                  icon: const Icon(Icons.fingerprint),
                  label: const Text('Usar huella dactilar', style: TextStyle(fontSize: 15)),
                ),
              ],
              const Spacer(),
              const Text(
                'Tus contraseñas se guardan cifradas solo en este móvil',
                style: TextStyle(fontSize: 12, color: AppColors.textoSecundario),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}
