import '../database.dart';
import '../models/adulto_mayor.dart';
import 'repositorio.dart';

class AdultoMayorRepository extends Repositorio<AdultoMayor> {
  @override
  String get tabla => 'adulto_mayor';
  @override
  String get columnaId => 'id_adulto';
  @override
  int? idDe(AdultoMayor a) => a.id;
  @override
  Map<String, Object?> aMapa(AdultoMayor a) => a.toMap();
  @override
  AdultoMayor desdeMapa(Map<String, Object?> f) => AdultoMayor.fromMap(f);

  Future<AdultoMayor?> primeroDe(int idUsuario) async {
    final db = await AppDatabase.instance;
    final filas = await db.query(tabla,
        where: 'id_usuario = ?', whereArgs: [idUsuario], limit: 1);
    return filas.isEmpty ? null : AdultoMayor.fromMap(filas.first);
  }
}
