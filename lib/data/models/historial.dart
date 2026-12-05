import 'recordatorio.dart';
import 'tratamiento.dart';

enum EstadoToma { tomada, noTomada, pospuesta }

/// Registro de lo que ocurrió con una toma programada.
class Historial {
  final int? id;
  final int idRecordatorio;
  final DateTime fechaProgramada;
  final DateTime? fechaToma;
  final EstadoToma estado;

  const Historial({
    this.id,
    required this.idRecordatorio,
    required this.fechaProgramada,
    this.fechaToma,
    required this.estado,
  });

  Map<String, Object?> toMap() => {
        'id_historial': id,
        'id_recordatorio': idRecordatorio,
        'fecha_programada': fechaProgramada.toIso8601String(),
        'fecha_toma': fechaToma?.toIso8601String(),
        'estado': estado.name,
      };

  factory Historial.fromMap(Map<String, Object?> m) => Historial(
        id: m['id_historial'] as int?,
        idRecordatorio: m['id_recordatorio'] as int,
        fechaProgramada: DateTime.parse(m['fecha_programada'] as String),
        fechaToma: m['fecha_toma'] == null
            ? null
            : DateTime.parse(m['fecha_toma'] as String),
        estado: EstadoToma.values.byName(m['estado'] as String),
      );
}

/// Toma concreta de un día: junta recordatorio + tratamiento + (si existe) su registro.
class TomaProgramada {
  final Recordatorio recordatorio;
  final Tratamiento tratamiento;
  final DateTime fechaProgramada;
  final Historial? registro;

  const TomaProgramada({
    required this.recordatorio,
    required this.tratamiento,
    required this.fechaProgramada,
    this.registro,
  });

  EstadoToma? get estado => registro?.estado;
  bool get tomada => estado == EstadoToma.tomada;
  bool get pendiente => estado == null || estado == EstadoToma.pospuesta;

  String get nombre => tratamiento.medicamento?.nombre ?? 'Medicamento';
  String get concentracion => tratamiento.medicamento?.concentracion ?? '';
}
