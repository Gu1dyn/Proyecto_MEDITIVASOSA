/// Persona que toma los medicamentos.
class AdultoMayor {
  final int? id;
  final int idUsuario;
  final String nombre;
  final String? fechaNacimiento;
  final String? vereda;

  const AdultoMayor({
    this.id,
    required this.idUsuario,
    required this.nombre,
    this.fechaNacimiento,
    this.vereda,
  });

  Map<String, Object?> toMap() => {
        'id_adulto': id,
        'id_usuario': idUsuario,
        'nombre': nombre,
        'fecha_nacimiento': fechaNacimiento,
        'vereda': vereda,
      };

  factory AdultoMayor.fromMap(Map<String, Object?> m) => AdultoMayor(
        id: m['id_adulto'] as int?,
        idUsuario: m['id_usuario'] as int,
        nombre: m['nombre'] as String,
        fechaNacimiento: m['fecha_nacimiento'] as String?,
        vereda: m['vereda'] as String?,
      );
}
