import 'package:flutter/material.dart';

import '../../core/pantalla_pendiente.dart';

/// Pantalla 03 · Agregar medicamento — paso 1 de 2 (Figma 03)
///
/// 🔧 PENDIENTE — Responsable: ________
///
/// Formulario con validación: nombre, concentración, presentación
/// (AppConstants.presentaciones), cantidad por toma, vía (AppConstants.vias)
/// y notas opcionales. Al terminar NO guarda todavía: pasa los datos al paso 2.
///
/// Ya está integrado:
/// ```dart
/// final medicamento = Medicamento(nombre: ..., concentracion: ...,
///     presentacion: ..., viaAdministracion: ...);
/// final tratamiento = Tratamiento(
///     idAdulto: AuthService.instance.adultoActual!.id!,
///     idMedicamento: 0,                 // se asigna al guardar
///     cantidadPorToma: '1 tableta',
///     fechaInicio: DateTime.now(),
///     notas: ...);
/// Navigator.of(context).push(MaterialPageRoute(
///   builder: (_) => ScheduleConfigScreen.nuevo(
///       medicamento: medicamento, tratamiento: tratamiento)));
/// ```
class AddMedicationScreen extends StatelessWidget {
  const AddMedicationScreen({super.key});

  @override
  Widget build(BuildContext context) => const PantallaPendiente(
        conScaffold: true,
        titulo: 'Nuevo medicamento',
        figma: 'Figma 03',
        descripcion: 'Formulario del medicamento (paso 1 de 2).',
      );
}
