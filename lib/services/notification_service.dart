import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import '../core/constants.dart';
import '../data/models/historial.dart';
import '../data/models/recordatorio.dart';
import '../data/models/tratamiento.dart';
import '../data/repositories/tratamiento_repository.dart';

/// Notificaciones LOCALES (no se envía nada a terceros).
/// Cada horario crea una alarma semanal por cada día elegido.
class NotificationService {
  NotificationService._();
  static final NotificationService instance = NotificationService._();

  final _plugin = FlutterLocalNotificationsPlugin();

  /// Se ejecuta cuando la persona toca una notificación (la configura main.dart).
  Future<void> Function(int idRecordatorio)? alAbrir;

  /// Id del recordatorio que abrió la app (si se abrió desde una notificación).
  int? idInicial;

  static const _detalles = NotificationDetails(
    android: AndroidNotificationDetails(
      'tomas',
      'Recordatorios de medicamentos',
      channelDescription: 'Avisos para tomar tus medicamentos a tiempo',
      importance: Importance.max,
      priority: Priority.high,
      playSound: true,
      enableVibration: true,
    ),
  );

  Future<void> init() async {
    tz_data.initializeTimeZones();
    tz.setLocalLocation(tz.getLocation('America/Bogota'));

    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    await _plugin.initialize(
      const InitializationSettings(android: android),
      onDidReceiveNotificationResponse: (resp) {
        final id = int.tryParse(resp.payload ?? '');
        if (id != null) alAbrir?.call(id);
      },
    );

    await _plugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();

    final lanzamiento = await _plugin.getNotificationAppLaunchDetails();
    if (lanzamiento?.didNotificationLaunchApp ?? false) {
      idInicial =
          int.tryParse(lanzamiento!.notificationResponse?.payload ?? '');
    }
  }

  int _idNotificacion(int idRecordatorio, int diaSemana) =>
      idRecordatorio * 10 + diaSemana;

  tz.TZDateTime _proximaFecha(int diaSemana, int hora, int minuto) {
    final ahora = tz.TZDateTime.now(tz.local);
    var f = tz.TZDateTime(tz.local, ahora.year, ahora.month, ahora.day, hora, minuto);
    while (f.weekday != diaSemana || f.isBefore(ahora)) {
      f = f.add(const Duration(days: 1));
    }
    return f;
  }

  /// Cancela todo y vuelve a programar los horarios vigentes.
  /// Se llama al abrir la app y después de cualquier cambio de horarios.
  Future<void> reprogramarTodo() async {
    await _plugin.cancelAll();
    for (final h in await TratamientoRepository().horarios()) {
      await programar(h.recordatorio, h.tratamiento);
    }
  }

  Future<void> programar(Recordatorio r, Tratamiento t) async {
    if (!r.activo || !r.notificar || r.id == null) return;
    final cuerpo =
        '${t.medicamento?.nombreCompleto ?? 'Tu medicamento'} · ${t.cantidadPorToma}';
    for (final dia in r.diasSemana) {
      await _plugin.zonedSchedule(
        _idNotificacion(r.id!, dia),
        'Es hora de tu toma',
        cuerpo,
        _proximaFecha(dia, r.horas, r.minutos),
        _detalles,
        payload: '${r.id}',
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
        matchDateTimeComponents: DateTimeComponents.dayOfWeekAndTime,
      );
    }
  }

  /// "Recordarme en 10 minutos": una alarma única.
  Future<void> posponer(TomaProgramada toma,
      {int minutos = AppConstants.minutosPosponer}) async {
    await _plugin.zonedSchedule(
      900000000 + toma.recordatorio.id!,
      'Recordatorio: ${toma.nombre}',
      'Quedó pendiente tu toma de las ${Formato.hora(toma.fechaProgramada)}',
      tz.TZDateTime.now(tz.local).add(Duration(minutes: minutos)),
      _detalles,
      payload: '${toma.recordatorio.id}',
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
    );
  }
}
