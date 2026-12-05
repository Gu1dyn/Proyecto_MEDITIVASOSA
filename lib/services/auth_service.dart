import '../core/seguridad.dart';
import '../data/models/adulto_mayor.dart';
import '../data/models/usuario.dart';
import '../data/repositories/adulto_mayor_repository.dart';
import '../data/repositories/usuario_repository.dart';

/// Maneja la sesión local (sin servidor). Patrón Singleton.
class AuthService {
  AuthService._();
  static final AuthService instance = AuthService._();

  final _usuarios = UsuarioRepository();
  final _adultos = AdultoMayorRepository();

  Usuario? usuarioActual;
  AdultoMayor? adultoActual;

  bool get haySesion => usuarioActual != null;

  Future<bool> iniciarSesion(String usuario, String clave) async {
    final u = await _usuarios.buscarPorUsuario(usuario.trim().toLowerCase());
    if (u == null || u.claveHash != Seguridad.hash(clave)) return false;
    usuarioActual = u;
    adultoActual = await _adultos.primeroDe(u.id!);
    return true;
  }

  void cerrarSesion() {
    usuarioActual = null;
    adultoActual = null;
  }
}
