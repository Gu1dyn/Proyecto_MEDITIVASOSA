import 'package:flutter/material.dart';

import '../../core/pantalla_pendiente.dart';

/// Pantalla 01 · Inicio (Figma 01)
///
/// 🔧 PENDIENTE — Responsable: ________
///
/// Debe mostrar: saludo según la hora ("Buenos días, María"), fecha,
/// progreso del día ("1 de 4 tomas"), tarjeta "Tu próxima toma" con botón
/// "Ya lo tomé" y la lista "Más tarde".
///
/// Ya está integrado (solo hay que llamarlo):
/// ```dart
/// // Tomas de hoy: List<TomaProgramada> (ordenadas por hora)
/// final tomas = await TratamientoRepository().tomasDelDia(DateTime.now());
/// tomas.where((t) => t.pendiente)   // pendientes (sin registro o pospuestas)
/// tomas.where((t) => t.tomada)      // ya tomadas
///
/// // Marcar una toma como tomada
/// await HistorialRepository().registrar(
///     toma.recordatorio.id!, toma.fechaProgramada, EstadoToma.tomada);
/// notificarCambioDatos(); // avisa a las demás pantallas
///
/// // Nombre de quien inició sesión
/// AuthService.instance.adultoActual?.nombre
///
/// // Recargar cuando cambien los datos
/// refrescoGlobal.addListener(_cargar);   // y removeListener en dispose()
/// ```
/// Utilidades: Formato.saludo(), Formato.fechaLarga(), Formato.hora() en core/constants.dart.
/// Al tocar una toma, abrir: ReminderScreen(toma: toma).
/// Extras opcionales: menú con `crearPin(context)` y `AuthService.instance.cerrarSesion()`.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) => const PantallaPendiente(
        titulo: 'Inicio',
        figma: 'Figma 01',
        descripcion: 'Saludo, progreso del día y próxima toma.',
      );
}
