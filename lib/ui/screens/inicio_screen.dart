import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/app_theme.dart';
import '../../data/models/categoria.dart';
import '../../data/models/cuenta.dart';
import '../../data/repositories/cuenta_repository.dart';
import '../../services/vault_service.dart';
import 'nueva_cuenta_screen.dart';

/// Pantalla con la bóveda abierta. De momento muestra la lista básica de
/// cuentas para comprobar la HU2.1; el buscador y los filtros son la HU2.2 (Sprint 2).
class InicioScreen extends StatefulWidget {
  const InicioScreen({super.key});

  @override
  State<InicioScreen> createState() => _InicioScreenState();
}

class _InicioScreenState extends State<InicioScreen> {
  late final CuentaRepository _repo;
  List<Cuenta> _cuentas = [];
  Map<int, Categoria> _categorias = {};
  bool _cargando = true;

  @override
  void initState() {
    super.initState();
    _repo = CuentaRepository(context.read<VaultService>());
    _cargar();
  }

  Future<void> _cargar() async {
    final cuentas = await _repo.todas();
    final categorias = await _repo.categorias();
    if (!mounted) return;
    setState(() {
      _cuentas = cuentas;
      _categorias = {for (final c in categorias) c.id!: c};
      _cargando = false;
    });
  }

  Future<void> _nuevaCuenta() async {
    final guardada = await Navigator.of(context)
        .push<bool>(MaterialPageRoute(builder: (_) => const NuevaCuentaScreen()));
    if (guardada == true && mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Cuenta guardada y cifrada')));
      _cargar();
    }
  }

  @override
  Widget build(BuildContext context) {
    final vault = context.watch<VaultService>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mis cuentas', style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          IconButton(
            tooltip: 'Bloquear',
            icon: const Icon(Icons.lock),
            onPressed: vault.bloquear,
          ),
          // Provisional hasta tener la pantalla de Ajustes (HU5.3).
          PopupMenuButton<String>(
            onSelected: (_) async {
              if (vault.huellaActiva) return vault.desactivarHuella();
              final error = await vault.activarHuella();
              if (error != null && context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error)));
              }
            },
            itemBuilder: (_) => [
              CheckedPopupMenuItem(
                value: 'huella',
                checked: vault.huellaActiva,
                child: const Text('Desbloquear con huella'),
              ),
            ],
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        tooltip: 'Añadir cuenta',
        onPressed: _nuevaCuenta,
        child: const Icon(Icons.add),
      ),
      body: _cargando
          ? const Center(child: CircularProgressIndicator())
          : _cuentas.isEmpty
              ? const _SinCuentas()
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                  itemCount: _cuentas.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (_, i) {
                    final c = _cuentas[i];
                    final cat = _categorias[c.categoriaId];
                    return Card(
                      margin: EdgeInsets.zero,
                      color: AppColors.superficie,
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: AppColors.primarioContenedor,
                          child: Text(c.servicio.characters.first.toUpperCase(),
                              style: const TextStyle(
                                  color: AppColors.primario, fontWeight: FontWeight.bold)),
                        ),
                        title: Text(c.servicio, style: const TextStyle(fontWeight: FontWeight.w500)),
                        subtitle: Text([c.usuario, if (cat != null) cat.nombre].join(' · ')),
                        trailing: c.tiene2fa
                            ? const Tooltip(
                                message: '2FA activado',
                                child: Icon(Icons.verified_user, color: AppColors.estadoBien),
                              )
                            : null,
                      ),
                    );
                  },
                ),
    );
  }
}

class _SinCuentas extends StatelessWidget {
  const _SinCuentas();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(32),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Icon(Icons.inventory_2_outlined, size: 56, color: AppColors.textoSecundario),
          SizedBox(height: 12),
          Text('Todavía no tienes cuentas', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
          SizedBox(height: 6),
          Text('Pulsa + para añadir la primera. La contraseña se guarda cifrada.',
              textAlign: TextAlign.center, style: TextStyle(color: AppColors.textoSecundario)),
        ]),
      ),
    );
  }
}
