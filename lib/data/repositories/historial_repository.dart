import '../database.dart';
import '../models/historial.dart';
import 'repositorio.dart';

class HistorialRepository extends Repositorio<Historial> {
  @override
  String get tabla => 'historial';
  @override
  String get columnaId => 'id_historial';
  @override
  int? idDe(Historial h) => h.id;
  @override
  Map<String, Object?> aMapa(Historial h) => h.toMap();
  @override
  Historial desdeMapa(Map<String, Object?> f) => Historial.fromMap(f);

  /// Guarda (o actualiza) lo ocurrido con una toma. Si ya existe un registro
  /// para esa toma (por ejemplo "pospuesta"), lo reemplaza.
  Future<void> registrar(
      int idRecordatorio, DateTime programada, EstadoToma estado) async {
    final db = await AppDatabase.instance;
    final clave = programada.toIso8601String();
    final datos = <String, Object?>{
      'id_recordatorio': idRecordatorio,
      'fecha_programada': clave,
      'fecha_toma':
          estado == EstadoToma.tomada ? DateTime.now().toIso8601String() : null,
      'estado': estado.name,
    };
    final existentes = await db.query(tabla,
        where: 'id_recordatorio = ? AND fecha_programada = ?',
        whereArgs: [idRecordatorio, clave]);
    if (existentes.isEmpty) {
      await db.insert(tabla, datos);
    } else {
      await db.update(tabla, datos,
          where: 'id_historial = ?',
          whereArgs: [existentes.first['id_historial']]);
    }
  }

  /// Registros con fecha programada en [desde, hastaExclusivo).
  Future<List<Historial>> porRango(DateTime desde, DateTime hastaExclusivo) async {
    final db = await AppDatabase.instance;
    final filas = await db.query(tabla,
        where: 'fecha_programada >= ? AND fecha_programada < ?',
        whereArgs: [desde.toIso8601String(), hastaExclusivo.toIso8601String()]);
    return filas.map(Historial.fromMap).toList();
  }
}
