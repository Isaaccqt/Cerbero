import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/app_theme.dart';
import 'services/vault_service.dart';
import 'ui/screens/crear_maestra_screen.dart';
import 'ui/screens/desbloqueo_screen.dart';
import 'ui/screens/inicio_screen.dart';
import 'ui/widgets/autobloqueo.dart';

class CerberoApp extends StatelessWidget {
  CerberoApp({super.key});

  final _navigatorKey = GlobalKey<NavigatorState>();

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => VaultService()..iniciar(),
      child: MaterialApp(
        title: 'Cerbero',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.claro(),
        navigatorKey: _navigatorKey,
        builder: (context, child) =>
            Autobloqueo(navigatorKey: _navigatorKey, child: child!),
        home: const _Puerta(),
      ),
    );
  }
}

/// Decide qué pantalla mostrar según el estado de la bóveda.
class _Puerta extends StatelessWidget {
  const _Puerta();

  @override
  Widget build(BuildContext context) {
    final estado = context.watch<VaultService>().estado;
    return switch (estado) {
      EstadoBoveda.cargando => const Scaffold(body: Center(child: CircularProgressIndicator())),
      EstadoBoveda.sinCrear => const CrearMaestraScreen(),
      EstadoBoveda.bloqueada => const DesbloqueoScreen(),
      EstadoBoveda.desbloqueada => const InicioScreen(),
    };
  }
}
