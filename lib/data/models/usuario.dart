/// Persona que inicia sesión (adulto mayor o cuidador).
class Usuario {
  final int? id;
  final String nombre;
  final String usuario;
  final String claveHash;
  final String? pinHash;

  const Usuario({
    this.id,
    required this.nombre,
    required this.usuario,
    required this.claveHash,
    this.pinHash,
  });

  Usuario copyWith({String? pinHash}) => Usuario(
        id: id,
        nombre: nombre,
        usuario: usuario,
        claveHash: claveHash,
        pinHash: pinHash ?? this.pinHash,
      );

  Map<String, Object?> toMap() => {
        'id_usuario': id,
        'nombre': nombre,
        'usuario': usuario,
        'clave_hash': claveHash,
        'pin_hash': pinHash,
      };

  factory Usuario.fromMap(Map<String, Object?> m) => Usuario(
        id: m['id_usuario'] as int?,
        nombre: m['nombre'] as String,
        usuario: m['usuario'] as String,
        claveHash: m['clave_hash'] as String,
        pinHash: m['pin_hash'] as String?,
      );
}
