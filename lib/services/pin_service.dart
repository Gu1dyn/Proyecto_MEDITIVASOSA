import '../core/seguridad.dart';
import '../data/repositories/usuario_repository.dart';
import 'auth_service.dart';

/// PIN de 4 dígitos que protege las acciones delicadas
/// (cambiar horarios y eliminar medicamentos).
class PinService {
  static final _usuarios = UsuarioRepository();

  static bool esValido(String pin) => RegExp(r'^\d{4}$').hasMatch(pin);

  static Future<bool> verificar(String pin) async {
    final hash = AuthService.instance.usuarioActual?.pinHash;
    if (hash == null) return true; // aún sin PIN configurado
    return hash == Seguridad.hash(pin);
  }

  static Future<bool> establecer(String pin) async {
    final actual = AuthService.instance.usuarioActual;
    if (actual == null || !esValido(pin)) return false;
    final actualizado = actual.copyWith(pinHash: Seguridad.hash(pin));
    await _usuarios.actualizar(actualizado);
    AuthService.instance.usuarioActual = actualizado;
    return true;
  }
}
