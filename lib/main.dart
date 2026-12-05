import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'core/app_theme.dart';
import 'core/constants.dart';
import 'data/database.dart';
import 'data/repositories/tratamiento_repository.dart';
import 'features/auth/login_screen.dart';
import 'features/reminder/reminder_screen.dart';
import 'services/notification_service.dart';

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('es');
  await AppDatabase.instance;

  final notificaciones = NotificationService.instance;
  await notificaciones.init();
  notificaciones.alAbrir = _abrirRecordatorio;
  await notificaciones.reprogramarTodo();

  runApp(const MeditibasosaApp());

  // Si la app se abrió tocando una notificación, mostrar esa toma.
  WidgetsBinding.instance.addPostFrameCallback((_) {
    final id = notificaciones.idInicial;
    if (id != null) _abrirRecordatorio(id);
  });
}

/// Abre la pantalla "Es hora de tu toma" para el recordatorio de la notificación.
Future<void> _abrirRecordatorio(int idRecordatorio) async {
  final tomas = await TratamientoRepository().tomasDelDia(DateTime.now());
  final delRecordatorio =
      tomas.where((t) => t.recordatorio.id == idRecordatorio).toList();
  if (delRecordatorio.isEmpty) return;
  // La más cercana a la hora actual.
  final ahora = DateTime.now();
  delRecordatorio.sort((a, b) => a.fechaProgramada
      .difference(ahora)
      .abs()
      .compareTo(b.fechaProgramada.difference(ahora).abs()));
  navigatorKey.currentState?.push(
    MaterialPageRoute(builder: (_) => ReminderScreen(toma: delRecordatorio.first)),
  );
}

class MeditibasosaApp extends StatelessWidget {
  const MeditibasosaApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: AppConstants.nombreApp,
        navigatorKey: navigatorKey,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        locale: const Locale('es', 'CO'),
        supportedLocales: const [Locale('es', 'CO'), Locale('es')],
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: const LoginScreen(),
      );
}
