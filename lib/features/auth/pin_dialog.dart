import 'package:flutter/material.dart';

import '../../services/pin_service.dart';

final _estiloBoton = FilledButton.styleFrom(minimumSize: const Size(110, 48));
const _estiloPin = TextStyle(fontSize: 28, letterSpacing: 12);

/// Pide el PIN de 4 dígitos. Devuelve true si es correcto.
Future<bool> pedirPin(BuildContext context,
    {String motivo = 'Escribe tu PIN para continuar.'}) async {
  final controlador = TextEditingController();
  String? error;
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setEstado) => AlertDialog(
        title: const Text('PIN de seguridad'),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          Text(motivo),
          const SizedBox(height: 12),
          TextField(
            controller: controlador,
            autofocus: true,
            obscureText: true,
            keyboardType: TextInputType.number,
            maxLength: 4,
            textAlign: TextAlign.center,
            style: _estiloPin,
            decoration: InputDecoration(errorText: error, counterText: ''),
          ),
        ]),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancelar')),
          FilledButton(
            style: _estiloBoton,
            onPressed: () async {
              final valido = await PinService.verificar(controlador.text);
              if (valido) {
                if (ctx.mounted) Navigator.pop(ctx, true);
              } else {
                setEstado(() => error = 'PIN incorrecto');
              }
            },
            child: const Text('Confirmar'),
          ),
        ],
      ),
    ),
  );
  controlador.dispose();
  return ok ?? false;
}

/// Permite crear o cambiar el PIN.
Future<bool> crearPin(BuildContext context) async {
  final controlador = TextEditingController();
  String? error;
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setEstado) => AlertDialog(
        title: const Text('Nuevo PIN'),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          const Text('Elige 4 números. Lo usarás para cambiar horarios o eliminar medicamentos.'),
          const SizedBox(height: 12),
          TextField(
            controller: controlador,
            autofocus: true,
            obscureText: true,
            keyboardType: TextInputType.number,
            maxLength: 4,
            textAlign: TextAlign.center,
            style: _estiloPin,
            decoration: InputDecoration(errorText: error, counterText: ''),
          ),
        ]),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancelar')),
          FilledButton(
            style: _estiloBoton,
            onPressed: () async {
              if (!PinService.esValido(controlador.text)) {
                setEstado(() => error = 'Deben ser 4 números');
                return;
              }
              await PinService.establecer(controlador.text);
              if (ctx.mounted) Navigator.pop(ctx, true);
            },
            child: const Text('Guardar'),
          ),
        ],
      ),
    ),
  );
  controlador.dispose();
  return ok ?? false;
}
