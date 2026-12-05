import 'medicamento.dart';

/// Relaciona a un adulto mayor con un medicamento y la dosis indicada.
class Tratamiento {
  final int? id;
  final int idAdulto;
  final int idMedicamento;
  final String cantidadPorToma;
  final DateTime fechaInicio;
  final String? notas;

  /// Se llena cuando la consulta hace JOIN con la tabla medicamento.
  final Medicamento? medicamento;

  const Tratamiento({
    this.id,
    required this.idAdulto,
    required this.idMedicamento,
    required this.cantidadPorToma,
    required this.fechaInicio,
    this.notas,
    this.medicamento,
  });

  Tratamiento copyWith({DateTime? fechaInicio}) => Tratamiento(
        id: id,
        idAdulto: idAdulto,
        idMedicamento: idMedicamento,
        cantidadPorToma: cantidadPorToma,
        fechaInicio: fechaInicio ?? this.fechaInicio,
        notas: notas,
        medicamento: medicamento,
      );

  /// Ej.: '1 tableta · Vía oral'
  String get resumenDosis {
    final via = medicamento?.viaAdministracion;
    return via == null ? cantidadPorToma : '$cantidadPorToma · Vía ${via.toLowerCase()}';
  }

  Map<String, Object?> toMap() => {
        'id_tratamiento': id,
        'id_adulto': idAdulto,
        'id_medicamento': idMedicamento,
        'cantidad_por_toma': cantidadPorToma,
        'fecha_inicio': fechaInicio.toIso8601String(),
        'notas': notas,
      };

  factory Tratamiento.fromMap(Map<String, Object?> m) => Tratamiento(
        id: m['id_tratamiento'] as int?,
        idAdulto: m['id_adulto'] as int,
        idMedicamento: m['id_medicamento'] as int,
        cantidadPorToma: m['cantidad_por_toma'] as String,
        fechaInicio: DateTime.parse(m['fecha_inicio'] as String),
        notas: m['notas'] as String?,
        medicamento: m.containsKey('m_nombre')
            ? Medicamento(
                id: m['id_medicamento'] as int?,
                nombre: m['m_nombre'] as String,
                concentracion: m['m_concentracion'] as String?,
                presentacion: m['m_presentacion'] as String?,
                viaAdministracion: m['m_via'] as String?,
              )
            : null,
      );
}
