class Medicamento {
  final int? id;
  final String nombre;
  final String? concentracion;
  final String? presentacion;
  final String? viaAdministracion;

  const Medicamento({
    this.id,
    required this.nombre,
    this.concentracion,
    this.presentacion,
    this.viaAdministracion,
  });

  /// Ej.: 'Losartán · 50 mg'
  String get nombreCompleto =>
      (concentracion == null || concentracion!.isEmpty)
          ? nombre
          : '$nombre · $concentracion';

  Map<String, Object?> toMap() => {
        'id_medicamento': id,
        'nombre': nombre,
        'concentracion': concentracion,
        'presentacion': presentacion,
        'via_administracion': viaAdministracion,
      };

  factory Medicamento.fromMap(Map<String, Object?> m) => Medicamento(
        id: m['id_medicamento'] as int?,
        nombre: m['nombre'] as String,
        concentracion: m['concentracion'] as String?,
        presentacion: m['presentacion'] as String?,
        viaAdministracion: m['via_administracion'] as String?,
      );
}
