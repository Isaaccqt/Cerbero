import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../services/vault_service.dart';

/// HU1.4: bloquea la bóveda automáticamente
///  - tras [VaultService.minutosBloqueo] minutos sin tocar la pantalla, y
///  - en cuanto la app pasa a segundo plano.
/// Al bloquearse cierra cualquier pantalla abierta para que no quede nada a la vista.
class Autobloqueo extends StatefulWidget {
  const Autobloqueo({super.key, required this.navigatorKey, required this.child});

  final GlobalKey<NavigatorState> navigatorKey;
  final Widget child;

  @override
  State<Autobloqueo> createState() => _AutobloqueoState();
}

class _AutobloqueoState extends State<Autobloqueo> with WidgetsBindingObserver {
  VaultService? _vault;
  EstadoBoveda? _estadoAnterior;
  Timer? _temporizador;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final vault = context.read<VaultService>();
    if (!identical(vault, _vault)) {
      _vault?.removeListener(_alCambiarEstado);
      _vault = vault..addListener(_alCambiarEstado);
      _alCambiarEstado();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _vault?.removeListener(_alCambiarEstado);
    _temporizador?.cancel();
    super.dispose();
  }

  void _alCambiarEstado() {
    final estado = _vault!.estado;
    if (estado == EstadoBoveda.desbloqueada) {
      if (_estadoAnterior != EstadoBoveda.desbloqueada) _reiniciarTemporizador();
    } else {
      _temporizador?.cancel();
      if (_estadoAnterior == EstadoBoveda.desbloqueada) {
        // Vuelve a la primera pantalla (la de desbloqueo).
        widget.navigatorKey.currentState?.popUntil((r) => r.isFirst);
      }
    }
    _estadoAnterior = estado;
  }

  void _reiniciarTemporizador() {
    final vault = _vault;
    if (vault == null || vault.estado != EstadoBoveda.desbloqueada) return;
    _temporizador?.cancel();
    _temporizador = Timer(Duration(minutes: vault.minutosBloqueo), vault.bloquear);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final vault = _vault;
    if (vault == null || vault.dialogoSistemaAbierto) return;
    if (state == AppLifecycleState.paused || state == AppLifecycleState.hidden) {
      vault.bloquear();
    }
  }

  @override
  Widget build(BuildContext context) {
    // Cualquier toque en la pantalla cuenta como actividad.
    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: (_) => _reiniciarTemporizador(),
      child: widget.child,
    );
  }
}
