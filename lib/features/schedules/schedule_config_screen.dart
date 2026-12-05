import 'package:flutter/material.dart';

import '../../core/pantalla_pendiente.dart';
import '../../data/models/medicamento.dart';
import '../../data/models/tratamiento.dart';

/// Pantalla 04 · Horario de toma (Figma 04)
///
/// 🔧 PENDIENTE — Responsable: ________
///
/// Sirve para dos casos (ya definidos por los constructores):
///  - `ScheduleConfigScreen.nuevo(...)`  → paso 2 de 2 al agregar un medicamento.
///  - `ScheduleConfigScreen.editar(...)` → cambiar el horario de uno existente.
///
/// Debe permitir: elegir días (1 = lunes … 7 = domingo), una o varias horas,
/// activar/desactivar el recordatorio y la fecha de inicio.
///
/// Ya está integrado:
/// ```dart
/// final recordatorios = [
///   Recordatorio(idTratamiento: widget.tratamiento.id ?? 0,
///       hora: Formato.claveHora(8, 0),   // '08:00'
///       dias: '1,2,3,4,5,6,7',
///       notificar: true),
/// ];
///
/// // Caso NUEVO: guarda medicamento + tratamiento + horarios en una transacción
/// await TratamientoRepository().crearCompleto(medicamento, tratamiento, recordatorios);
///
/// // Caso EDITAR: pedir PIN antes (pedirPin) y luego
/// await TratamientoRepository().actualizar(tratamiento);
/// await RecordatorioRepository().reemplazar(tratamiento.id!, recordatorios);
///
/// // En ambos casos, al final:
/// await NotificationService.instance.reprogramarTodo();
/// notificarCambioDatos();
/// Navigator.of(context).popUntil((r) => r.isFirst);
/// ```
/// Al editar, los horarios actuales se leen con
/// `RecordatorioRepository().porTratamiento(tratamiento.id!)`.
class ScheduleConfigScreen extends StatelessWidget {
  final Medicamento? medicamentoNuevo; // null = se está editando
  final Tratamiento tratamiento;

  const ScheduleConfigScreen._(this.medicamentoNuevo, this.tratamiento);

  factory ScheduleConfigScreen.nuevo(
          {required Medicamento medicamento, required Tratamiento tratamiento}) =>
      ScheduleConfigScreen._(medicamento, tratamiento);

  factory ScheduleConfigScreen.editar({required Tratamiento tratamiento}) =>
      ScheduleConfigScreen._(null, tratamiento);

  @override
  Widget build(BuildContext context) => const PantallaPendiente(
        conScaffold: true,
        titulo: 'Horario de toma',
        figma: 'Figma 04',
        descripcion: 'Días, horas, recordatorio y fecha de inicio.',
      );
}
