import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/app_theme.dart';
import '../../core/validadores_cuenta.dart';
import '../../data/models/categoria.dart';
import '../../data/repositories/cuenta_repository.dart';
import '../../services/vault_service.dart';
import '../widgets/campo_password.dart';

/// HU2.1: pantalla "4 · Nueva cuenta" del diseño en Figma.
/// (El medidor de fortaleza y el botón Generar llegan en el Sprint 2: HU3.1 y HU3.4.)
class NuevaCuentaScreen extends StatefulWidget {
  const NuevaCuentaScreen({super.key});

  @override
  State<NuevaCuentaScreen> createState() => _NuevaCuentaScreenState();
}

class _NuevaCuentaScreenState extends State<NuevaCuentaScreen> {
  final _form = GlobalKey<FormState>();
  final _servicio = TextEditingController();
  final _usuario = TextEditingController();
  final _password = TextEditingController();
  final _url = TextEditingController();
  final _notas = TextEditingController();

  late final CuentaRepository _repo;
  List<Categoria> _categorias = [];
  int? _categoriaId;
  bool _tiene2fa = false;
  bool _guardando = false;

  @override
  void initState() {
    super.initState();
    _repo = CuentaRepository(context.read<VaultService>());
    _repo.categorias().then((c) {
      if (mounted) setState(() => _categorias = c);
    });
  }

  @override
  void dispose() {
    for (final c in [_servicio, _usuario, _password, _url, _notas]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _guardar() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _guardando = true);
    try {
      await _repo.anadir(
        servicio: _servicio.text,
        usuario: _usuario.text,
        password: _password.text,
        url: _url.text,
        categoriaId: _categoriaId,
        tiene2fa: _tiene2fa,
        notas: _notas.text,
      );
      if (mounted) Navigator.of(context).pop(true);
    } catch (e) {
      if (!mounted) return;
      setState(() => _guardando = false);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('No se pudo guardar la cuenta: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    const separacion = SizedBox(height: 14);
    return Scaffold(
      appBar: AppBar(title: const Text('Nueva cuenta')),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          children: [
            TextFormField(
              controller: _servicio,
              decoration: const InputDecoration(labelText: 'Servicio', hintText: 'Netflix'),
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.next,
              validator: ValidadoresCuenta.servicio,
            ),
            separacion,
            TextFormField(
              controller: _usuario,
              decoration: const InputDecoration(labelText: 'Usuario o email'),
              keyboardType: TextInputType.emailAddress,
              autocorrect: false,
              textInputAction: TextInputAction.next,
              validator: ValidadoresCuenta.usuario,
            ),
            separacion,
            CampoPassword(
              controller: _password,
              etiqueta: 'Contraseña',
              textInputAction: TextInputAction.next,
              validator: ValidadoresCuenta.password,
            ),
            separacion,
            DropdownButtonFormField<int?>(
              value: _categoriaId,
              decoration: const InputDecoration(labelText: 'Categoría'),
              items: [
                const DropdownMenuItem(value: null, child: Text('Sin categoría')),
                ..._categorias.map((c) => DropdownMenuItem(value: c.id, child: Text(c.nombre))),
              ],
              onChanged: (v) => setState(() => _categoriaId = v),
            ),
            separacion,
            TextFormField(
              controller: _url,
              decoration: const InputDecoration(labelText: 'Web (opcional)', hintText: 'netflix.com'),
              keyboardType: TextInputType.url,
              autocorrect: false,
              validator: ValidadoresCuenta.url,
            ),
            separacion,
            Card(
              margin: EdgeInsets.zero,
              color: AppColors.superficie,
              child: SwitchListTile(
                title: const Text('Tengo la verificación en 2 pasos'),
                value: _tiene2fa,
                onChanged: (v) => setState(() => _tiene2fa = v),
              ),
            ),
            separacion,
            TextFormField(
              controller: _notas,
              decoration: const InputDecoration(labelText: 'Notas (opcional)'),
              maxLines: 3,
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _guardando ? null : _guardar,
              child: _guardando
                  ? const SizedBox(
                      height: 22, width: 22, child: CircularProgressIndicator(strokeWidth: 2.5))
                  : const Text('Guardar cuenta'),
            ),
          ],
        ),
      ),
    );
  }
}
