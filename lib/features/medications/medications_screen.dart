import 'package:flutter/material.dart';

import '../../core/pantalla_pendiente.dart';

/// Pantalla 02 · Mis medicamentos (Figma 02)
///
/// 🔧 PENDIENTE — Responsable: ________
///
/// Debe mostrar: título, "N medicamentos en tu lista", botón "Agregar
/// medicamento" (abre AddMedicationScreen) y una tarjeta por medicamento
/// (nombre, concentración · cantidad, resumen "Una vez al día · todos los días").
///
/// Ya está integrado:
/// ```dart
/// final lista = await TratamientoRepository().listarConMedicamento(); // List<Tratamiento>
/// lista.first.medicamento?.nombre;  // datos del medicamento ya incluidos
/// lista.first.cantidadPorToma;
///
/// // Horarios vigentes (para el resumen "veces al día")
/// final recs = (await RecordatorioRepository().listar()).where((r) => r.activo);
/// recs.first.diasTexto;             // 'Todos los días'
///
/// // Eliminar (pedir PIN primero)
/// if (await pedirPin(context, motivo: '...')) {
///   await TratamientoRepository().eliminarTratamiento(t.id!);
///   await NotificationService.instance.reprogramarTodo();
///   notificarCambioDatos();
/// }
/// ```
/// Cambiar horario: Navigator.push(... ScheduleConfigScreen.editar(tratamiento: t)).
class MedicationsScreen extends StatelessWidget {
  const MedicationsScreen({super.key});

  @override
  Widget build(BuildContext context) => const PantallaPendiente(
        titulo: 'Mis medicamentos',
        figma: 'Figma 02',
        descripcion: 'Lista de medicamentos con opción de agregar, cambiar horario y eliminar.',
      );
}
