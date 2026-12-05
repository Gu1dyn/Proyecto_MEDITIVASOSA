import 'package:flutter/material.dart';

import '../../core/pantalla_pendiente.dart';

/// Pantalla 06 · Horarios (Figma 06)
///
/// 🔧 PENDIENTE — Responsable: ________
///
/// Debe mostrar los horarios programados agrupados por días
/// ("Todos los días · 4 tomas"), cada uno con hora, medicamento y el botón
/// "Cambiar horario"; y un botón "Añadir horario".
///
/// Ya está integrado:
/// ```dart
/// // List<Horario> = ({Recordatorio recordatorio, Tratamiento tratamiento}), ordenada por hora
/// final horarios = await TratamientoRepository().horarios();
/// h.recordatorio.diasTexto;                // para agrupar
/// Formato.horaTexto(h.recordatorio.hora);  // '8:00 a. m.'
/// h.tratamiento.medicamento?.nombreCompleto;
/// ```
/// "Cambiar horario" → ScheduleConfigScreen.editar(tratamiento: h.tratamiento).
/// "Añadir horario"  → elegir un tratamiento (listarConMedicamento) y abrir la misma pantalla.
class SchedulesScreen extends StatelessWidget {
  const SchedulesScreen({super.key});

  @override
  Widget build(BuildContext context) => const PantallaPendiente(
        titulo: 'Horarios',
        figma: 'Figma 06',
        descripcion: 'Horarios programados por día con opción de cambiarlos.',
      );
}
