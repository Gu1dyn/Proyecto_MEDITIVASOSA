import '../database.dart';
import '../models/recordatorio.dart';
import 'repositorio.dart';

class RecordatorioRepository extends Repositorio<Recordatorio> {
  @override
  String get tabla => 'recordatorio';
  @override
  String get columnaId => 'id_recordatorio';
  @override
  int? idDe(Recordatorio r) => r.id;
  @override
  Map<String, Object?> aMapa(Recordatorio r) => r.toMap();
  @override
  Recordatorio desdeMapa(Map<String, Object?> f) => Recordatorio.fromMap(f);

  /// Horarios vigentes de un tratamiento, ordenados por hora.
  Future<List<Recordatorio>> porTratamiento(int idTratamiento) async {
    final db = await AppDatabase.instance;
    final filas = await db.query(tabla,
        where: 'id_tratamiento = ? AND activo = 1',
        whereArgs: [idTratamiento],
        orderBy: 'hora');
    return filas.map(Recordatorio.fromMap).toList();
  }

  /// Cambia los horarios de un tratamiento. Los anteriores se desactivan (no se
  /// borran) para no perder el historial de tomas que ya registraron.
  Future<void> reemplazar(int idTratamiento, List<Recordatorio> nuevos) async {
    final db = await AppDatabase.instance;
    await db.transaction((txn) async {
      await txn.update(tabla, {'activo': 0},
          where: 'id_tratamiento = ? AND activo = 1',
          whereArgs: [idTratamiento]);
      for (final r in nuevos) {
        await txn.insert(
            tabla,
            r.toMap()
              ..remove('id_recordatorio')
              ..['id_tratamiento'] = idTratamiento);
      }
    });
  }
}
