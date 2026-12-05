import '../database.dart';
import '../models/usuario.dart';
import 'repositorio.dart';

class UsuarioRepository extends Repositorio<Usuario> {
  @override
  String get tabla => 'usuario';
  @override
  String get columnaId => 'id_usuario';
  @override
  int? idDe(Usuario u) => u.id;
  @override
  Map<String, Object?> aMapa(Usuario u) => u.toMap();
  @override
  Usuario desdeMapa(Map<String, Object?> f) => Usuario.fromMap(f);

  Future<Usuario?> buscarPorUsuario(String usuario) async {
    final db = await AppDatabase.instance;
    final filas =
        await db.query(tabla, where: 'usuario = ?', whereArgs: [usuario]);
    return filas.isEmpty ? null : Usuario.fromMap(filas.first);
  }
}
