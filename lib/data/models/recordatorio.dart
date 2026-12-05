import '../../core/constants.dart';

/// Una hora de toma repetida en ciertos días de la semana.
class Recordatorio {
  final int? id;
  final int idTratamiento;
  final String hora; // 'HH:mm'
  final String dias; // '1,2,3' (1 = lunes … 7 = domingo)
  final bool activo; // false = horario reemplazado (se conserva para el historial)
  final bool notificar; // true = suena la alarma

  const Recordatorio({
    this.id,
    required this.idTratamiento,
    required this.hora,
    required this.dias,
    this.activo = true,
    this.notificar = true,
  });

  int get horas => int.parse(hora.split(':')[0]);
  int get minutos => int.parse(hora.split(':')[1]);

  List<int> get diasSemana =>
      (dias.split(',').where((e) => e.isNotEmpty).map(int.parse).toList())
        ..sort();

  bool aplicaEn(DateTime fecha) => diasSemana.contains(fecha.weekday);

  String get diasTexto {
    final d = diasSemana;
    if (d.length == 7) return 'Todos los días';
    if (d.join(',') == '1,2,3,4,5') return 'Lunes a viernes';
    return d.map((n) => AppConstants.diasCortos[n - 1]).join(', ');
  }

  Map<String, Object?> toMap() => {
        'id_recordatorio': id,
        'id_tratamiento': idTratamiento,
        'hora': hora,
        'dias': dias,
        'activo': activo ? 1 : 0,
        'notificar': notificar ? 1 : 0,
      };

  factory Recordatorio.fromMap(Map<String, Object?> m) => Recordatorio(
        id: m['id_recordatorio'] as int?,
        idTratamiento: m['id_tratamiento'] as int,
        hora: m['hora'] as String,
        dias: m['dias'] as String,
        activo: (m['activo'] as int) == 1,
        notificar: (m['notificar'] as int) == 1,
      );
}
