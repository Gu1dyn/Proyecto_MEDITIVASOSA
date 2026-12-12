import 'package:flutter/material.dart';

import '../../core/app_theme.dart';
import '../../core/constants.dart';
import '../../data/models/historial.dart';
import '../../data/repositories/historial_repository.dart';
import '../../services/notification_service.dart';

/// Pantalla 05 · Es hora de tu toma.
class ReminderScreen extends StatelessWidget {
  final TomaProgramada toma;
  const ReminderScreen({super.key, required this.toma});

  Future<void> _registrar(BuildContext context, EstadoToma estado, String mensaje) async {
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    await HistorialRepository()
        .registrar(toma.recordatorio.id!, toma.fechaProgramada, estado);
    if (estado == EstadoToma.pospuesta) {
      await NotificationService.instance.posponer(toma);
    }
    notificarCambioDatos();
    messenger.showSnackBar(SnackBar(content: Text(mensaje)));
    navigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    final via = toma.tratamiento.medicamento?.viaAdministracion;
    return Scaffold(
      appBar: AppBar(title: const Text('Recordatorio')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: AppTheme.tarjeta(),
            child: Column(children: [
              const Text('Es hora de tu toma',
                  style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
              Text(Formato.fechaLarga(toma.fechaProgramada),
                  style: const TextStyle(color: AppColors.muted)),
              const SizedBox(height: 20),
              Container(
                height: 96,
                width: 96,
                decoration: BoxDecoration(
                    color: AppColors.amberLight, borderRadius: BorderRadius.circular(24)),
                child: const Icon(Icons.notifications_active,
                    size: 52, color: AppColors.amberDark),
              ),
              const SizedBox(height: 16),
              Text(Formato.hora(toma.fechaProgramada),
                  style: const TextStyle(fontSize: 40, fontWeight: FontWeight.bold)),
              const SizedBox(height: 6),
              Text(toma.nombre,
                  style: const TextStyle(
                      fontSize: 26, fontWeight: FontWeight.bold, color: AppColors.green)),
              Text('${toma.concentracion} · ${toma.tratamiento.cantidadPorToma}',
                  style: const TextStyle(fontSize: 18)),
              if (via != null) ...[
                const SizedBox(height: 10),
                Chip(label: Text('Vía ${via.toLowerCase()}')),
              ],
            ]),
          ),
          const SizedBox(height: 24),
          const Center(
              child: Text('¿Ya tomaste tu medicamento?',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold))),
          const SizedBox(height: 14),
          FilledButton.icon(
            onPressed: () => _registrar(context, EstadoToma.tomada, 'Toma registrada. ¡Muy bien!'),
            icon: const Icon(Icons.check_circle),
            label: const Text('Ya lo tomé', style: TextStyle(fontSize: 18)),
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(52)),
            onPressed: () => _registrar(context, EstadoToma.pospuesta,
                'Te recordaremos en ${AppConstants.minutosPosponer} minutos.'),
            icon: const Icon(Icons.timer_outlined),
            label: Text('Recordarme en ${AppConstants.minutosPosponer} minutos',
                style: const TextStyle(fontSize: 18)),
          ),
          const SizedBox(height: 10),
          TextButton(
            onPressed: () => _registrar(context, EstadoToma.noTomada, 'Quedó registrada como no tomada.'),
            child: const Text('No lo tomé', style: TextStyle(fontSize: 18)),
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: AppTheme.tarjeta(color: AppColors.greenLight),
            child: const Text(
                'Tú confirmas cada toma. Solo se guarda cuando tú lo confirmas.'),
          ),
        ],
      ),
    );
  }
}
