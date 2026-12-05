import 'package:flutter/material.dart';

import '../../core/pantalla_pendiente.dart';

/// Pantalla 07 · Historial de tomas (Figma 07)
///
/// 🔧 PENDIENTE — Responsable: ________
///
/// Debe mostrar un selector "Esta semana / Este mes", el rango de fechas y
/// las tomas agrupadas por día ("Hoy", "Ayer", …) con su estado:
/// tomada (hora real), no tomada, pospuesta o sin registro.
///
/// Ya está integrado:
/// ```dart
/// // Tomas programadas + su registro (si lo hay) en un rango de fechas
/// final tomas = await TratamientoRepository().tomasEnRango(desde, hasta); // List<TomaProgramada>
/// t.estado;                    // EstadoToma? (null = sin registro)
/// t.registro?.fechaToma;       // hora real de la toma
/// t.nombre; t.concentracion;
/// ```
/// Sugerencia: mostrar solo las tomas con registro o cuya hora ya pasó.
/// Los datos de ayer ya vienen sembrados (AppConstants.sembrarDatosDemo).
class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) => const PantallaPendiente(
        titulo: 'Historial de tomas',
        figma: 'Figma 07',
        descripcion: 'Tomas de la semana o del mes con su estado.',
      );
}
