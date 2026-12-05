import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';

/// Constantes generales de la aplicación.
class AppConstants {
  static const nombreApp = 'MEDITIBASOSA';
  static const minutosPosponer = 10;

  /// Si es true, la primera vez se crea un usuario y medicamentos de ejemplo
  /// (usuario: maria · clave: maria123 · PIN: 1234) para poder demostrar la app.
  static const sembrarDatosDemo = true;

  static const presentaciones = <String>[
    'Tableta', 'Cápsula', 'Jarabe', 'Gotas', 'Inyección', 'Crema'
  ];
  static const vias = <String>[
    'Oral', 'Sublingual', 'Tópica', 'Inhalada', 'Inyectable'
  ];

  /// Índice 0 = lunes (DateTime.weekday = 1).
  static const etiquetasDias = <String>['L', 'M', 'M', 'J', 'V', 'S', 'D'];
  static const diasCortos = <String>[
    'Lun', 'Mar', 'Mié', 'Jue', 'Vie', 'Sáb', 'Dom'
  ];
}

/// Patrón Observador sencillo: cada pantalla escucha este notificador y se
/// recarga cuando cambian los datos (se agrega, edita o registra algo).
final ValueNotifier<int> refrescoGlobal = ValueNotifier<int>(0);
void notificarCambioDatos() => refrescoGlobal.value++;

/// Utilidades de formato (hora, fechas, saludo) en español.
class Formato {
  static String hora(DateTime d) => DateFormat('h:mm a', 'es').format(d);

  /// Convierte '08:00' en '8:00 a. m.'
  static String horaTexto(String hhmm) {
    final p = hhmm.split(':');
    return hora(DateTime(2000, 1, 1, int.parse(p[0]), int.parse(p[1])));
  }

  static String claveHora(int h, int m) =>
      '${h.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')}';

  static String fechaLarga(DateTime d) =>
      mayuscula(DateFormat("EEEE, d 'de' MMMM", 'es').format(d));

  static String diaMes(DateTime d) => DateFormat("d 'de' MMMM", 'es').format(d);

  static String mayuscula(String s) =>
      s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);

  static String saludo(DateTime d) {
    if (d.hour < 12) return 'Buenos días';
    if (d.hour < 19) return 'Buenas tardes';
    return 'Buenas noches';
  }

  static DateTime soloFecha(DateTime d) => DateTime(d.year, d.month, d.day);
}
