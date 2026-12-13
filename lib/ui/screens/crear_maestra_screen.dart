import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/app_theme.dart';
import '../../core/validador_maestra.dart';
import '../../services/vault_service.dart';
import '../widgets/campo_password.dart';

/// HU1.1: la primera vez que se abre la app, el usuario crea su contraseña maestra.
class CrearMaestraScreen extends StatefulWidget {
  const CrearMaestraScreen({super.key});

  @override
  State<CrearMaestraScreen> createState() => _CrearMaestraScreenState();
}

class _CrearMaestraScreenState extends State<CrearMaestraScreen> {
  final _form = GlobalKey<FormState>();
  final _pass = TextEditingController();
  final _repetir = TextEditingController();
  bool _creando = false;

  @override
  void dispose() {
    _pass.dispose();
    _repetir.dispose();
    super.dispose();
  }

  Future<void> _crear() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _creando = true);
    try {
      await context.read<VaultService>().crearBoveda(_pass.text);
    } catch (e) {
      if (!mounted) return;
      setState(() => _creando = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('No se pudo crear la bóveda: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final texto = _pass.text;
    return Scaffold(
      body: SafeArea(
        child: Form(
          key: _form,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(28, 48, 28, 24),
            children: [
              const Center(
                child: CircleAvatar(
                  radius: 40,
                  backgroundColor: AppColors.primarioContenedor,
                  child: Icon(Icons.shield, size: 40, color: AppColors.primario),
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'Crea tu contraseña maestra',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              const Text(
                'Con ella se cifran todas tus cuentas. Es la única que tendrás que recordar.',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.textoSecundario),
              ),
              const SizedBox(height: 28),
              CampoPassword(
                controller: _pass,
                etiqueta: 'Contraseña maestra',
                textInputAction: TextInputAction.next,
                onChanged: (_) => setState(() {}),
                validator: (v) => ValidadorMaestra.esValida(v ?? '')
                    ? null
                    : 'No cumple todos los requisitos',
              ),
              const SizedBox(height: 12),
              ...ValidadorMaestra.reglas.map((r) {
                final ok = r.cumple(texto);
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  child: Row(children: [
                    Icon(ok ? Icons.check_circle : Icons.radio_button_unchecked,
                        size: 18, color: ok ? AppColors.estadoBien : AppColors.borde),
                    const SizedBox(width: 8),
                    Text(r.texto,
                        style: TextStyle(
                            color: ok ? AppColors.texto : AppColors.textoSecundario)),
                  ]),
                );
              }),
              const SizedBox(height: 16),
              CampoPassword(
                controller: _repetir,
                etiqueta: 'Repite la contraseña',
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => _crear(),
                validator: (v) => v == _pass.text ? null : 'Las contraseñas no coinciden',
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.estadoAviso.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Row(children: [
                  Icon(Icons.warning_amber, color: AppColors.estadoAviso),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Si la olvidas no se puede recuperar: no se guarda en ningún sitio.',
                    ),
                  ),
                ]),
              ),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: _creando ? null : _crear,
                child: _creando
                    ? const SizedBox(
                        height: 22, width: 22, child: CircularProgressIndicator(strokeWidth: 2.5))
                    : const Text('Crear bóveda'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
