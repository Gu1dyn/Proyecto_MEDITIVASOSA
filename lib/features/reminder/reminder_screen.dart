import 'package:flutter/material.dart';

import '../../core/pantalla_pendiente.dart';
import '../../data/models/historial.dart';

/// Pantalla 05 · Es hora de tu toma (Figma 05)
///
/// 🔧 PENDIENTE — Responsable: ________
///
/// Se abre al tocar una notificación (ya conectado en main.dart) o una toma
/// de la pantalla de Inicio. Recibe la toma concreta en [toma].
///
/// Botones: "Ya lo tomé", "Recordarme en 10 minutos" y "No lo tomé".
///
/// Ya está integrado:
/// ```dart
/// // Registrar el resultado
/// await HistorialRepository().registrar(
///     toma.recordatorio.id!, toma.fechaProgramada, EstadoToma.tomada); // o noTomada / pospuesta
///
/// // Si pospone: programa otra notificación en AppConstants.minutosPosponer minutos
/// await NotificationService.instance.posponer(toma);
///
/// notificarCambioDatos();
/// Navigator.of(context).pop();
/// ```
/// Datos útiles: toma.nombre, toma.concentracion, toma.tratamiento.resumenDosis,
/// Formato.hora(toma.fechaProgramada).
class ReminderScreen extends StatelessWidget {
  final TomaProgramada toma;
  const ReminderScreen({super.key, required this.toma});

  @override
  Widget build(BuildContext context) => PantallaPendiente(
        conScaffold: true,
        titulo: 'Es hora de tu toma',
        figma: 'Figma 05',
        descripcion: '${toma.nombre} · ${toma.concentracion}',
      );
}
