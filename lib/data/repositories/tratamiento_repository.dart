import '../../core/constants.dart';
import '../database.dart';
import '../models/historial.dart';
import '../models/medicamento.dart';
import '../models/recordatorio.dart';
import '../models/tratamiento.dart';
import 'historial_repository.dart';
import 'recordatorio_repository.dart';
import 'repositorio.dart';

typedef Horario = ({Recordatorio recordatorio, Tratamiento tratamiento});

class TratamientoRepository extends Repositorio<Tratamiento> {
  final _recordatorios = RecordatorioRepository();
  final _historial = HistorialRepository();

  @override
  String get tabla => 'tratamiento';
  @override
  String get columnaId => 'id_tratamiento';
  @override
  int? idDe(Tratamiento t) => t.id;
  @override
  Map<String, Object?> aMapa(Tratamiento t) => t.toMap();
  @override
  Tratamiento desdeMapa(Map<String, Object?> f) => Tratamiento.fromMap(f);

  /// Tratamientos con los datos del medicamento (JOIN).
  Future<List<Tratamiento>> listarConMedicamento() async {
    final db = await AppDatabase.instance;
    final filas = await db.rawQuery('''
      SELECT t.*, m.nombre AS m_nombre, m.concentracion AS m_concentracion,
             m.presentacion AS m_presentacion, m.via_administracion AS m_via
      FROM tratamiento t
      JOIN medicamento m ON m.id_medicamento = t.id_medicamento
      ORDER BY m.nombre COLLATE NOCASE''');
    return filas.map(Tratamiento.fromMap).toList();
  }

  /// Guarda medicamento + tratamiento + horarios en una sola transacción.
  Future<int> crearCompleto(
      Medicamento m, Tratamiento t, List<Recordatorio> horarios) async {
    final db = await AppDatabase.instance;
    return db.transaction((txn) async {
      final idMed =
          await txn.insert('medicamento', m.toMap()..remove('id_medicamento'));
      final idTrat = await txn.insert(
          tabla,
          t.toMap()
            ..remove('id_tratamiento')
            ..['id_medicamento'] = idMed);
      for (final r in horarios) {
        await txn.insert(
            'recordatorio',
            r.toMap()
              ..remove('id_recordatorio')
              ..['id_tratamiento'] = idTrat);
      }
      return idTrat;
    });
  }

  /// Elimina el tratamiento (y en cascada sus horarios e historial) y su medicamento.
  Future<void> eliminarTratamiento(int id) async {
    final db = await AppDatabase.instance;
    await db.transaction((txn) async {
      final fila = await txn.query(tabla,
          columns: ['id_medicamento'],
          where: 'id_tratamiento = ?',
          whereArgs: [id]);
      await txn.delete(tabla, where: 'id_tratamiento = ?', whereArgs: [id]);
      if (fila.isNotEmpty) {
        await txn.delete('medicamento',
            where: 'id_medicamento = ?',
            whereArgs: [fila.first['id_medicamento']]);
      }
    });
  }

  /// Todos los horarios vigentes con su tratamiento, ordenados por hora.
  Future<List<Horario>> horarios() async {
    final trat = {for (final t in await listarConMedicamento()) t.id!: t};
    final lista = <Horario>[];
    for (final r in await _recordatorios.listar()) {
      if (!r.activo) continue;
      final t = trat[r.idTratamiento];
      if (t != null) lista.add((recordatorio: r, tratamiento: t));
    }
    lista.sort((a, b) => a.recordatorio.hora.compareTo(b.recordatorio.hora));
    return lista;
  }

  Future<List<TomaProgramada>> tomasDelDia(DateTime dia) =>
      tomasEnRango(dia, dia);

  /// Construye las tomas de cada día entre [desde] y [hasta] (inclusive):
  /// las que corresponden según los horarios vigentes + sus registros.
  Future<List<TomaProgramada>> tomasEnRango(DateTime desde, DateTime hasta) async {
    final inicio = Formato.soloFecha(desde);
    final fin = DateTime(hasta.year, hasta.month, hasta.day + 1); // exclusivo

    final tratamientos = {for (final t in await listarConMedicamento()) t.id!: t};
    final recordatorios = await _recordatorios.listar();
    final registros = await _historial.porRango(inicio, fin);
    String clave(int idRec, DateTime f) => '$idRec|${f.toIso8601String()}';
    final porClave = {
      for (final h in registros) clave(h.idRecordatorio, h.fechaProgramada): h
    };

    final resultado = <TomaProgramada>[];
    final usadas = <String>{};

    for (var dia = inicio;
        dia.isBefore(fin);
        dia = DateTime(dia.year, dia.month, dia.day + 1)) {
      for (final r in recordatorios) {
        if (!r.activo || !r.aplicaEn(dia)) continue;
        final t = tratamientos[r.idTratamiento];
        if (t == null || dia.isBefore(Formato.soloFecha(t.fechaInicio))) continue;
        final programada = DateTime(dia.year, dia.month, dia.day, r.horas, r.minutos);
        final k = clave(r.id!, programada);
        usadas.add(k);
        resultado.add(TomaProgramada(
          recordatorio: r,
          tratamiento: t,
          fechaProgramada: programada,
          registro: porClave[k],
        ));
      }
    }

    // Registros de horarios que ya fueron reemplazados: se conservan en el historial.
    final porId = {for (final r in recordatorios) r.id!: r};
    for (final h in registros) {
      if (usadas.contains(clave(h.idRecordatorio, h.fechaProgramada))) continue;
      final r = porId[h.idRecordatorio];
      final t = r == null ? null : tratamientos[r.idTratamiento];
      if (r != null && t != null) {
        resultado.add(TomaProgramada(
            recordatorio: r,
            tratamiento: t,
            fechaProgramada: h.fechaProgramada,
            registro: h));
      }
    }

    resultado.sort((a, b) => a.fechaProgramada.compareTo(b.fechaProgramada));
    return resultado;
  }
}
