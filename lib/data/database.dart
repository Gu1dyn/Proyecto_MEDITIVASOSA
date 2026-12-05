import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../core/constants.dart';
import '../core/seguridad.dart';
import 'models/historial.dart';

/// Base de datos local SQLite (6 tablas). Patrón Singleton.
class AppDatabase {
  static Database? _db;

  static Future<Database> get instance async {
    if (_db != null) return _db!;
    final ruta = join(await getDatabasesPath(), 'meditibasosa.db');
    _db = await openDatabase(
      ruta,
      version: 1,
      onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
      onCreate: _crear,
    );
    return _db!;
  }

  static Future<void> _crear(Database db, int version) async {
    await db.execute('''
      CREATE TABLE usuario (
        id_usuario INTEGER PRIMARY KEY AUTOINCREMENT,
        nombre TEXT NOT NULL,
        usuario TEXT NOT NULL UNIQUE,
        clave_hash TEXT NOT NULL,
        pin_hash TEXT
      )''');

    await db.execute('''
      CREATE TABLE adulto_mayor (
        id_adulto INTEGER PRIMARY KEY AUTOINCREMENT,
        id_usuario INTEGER NOT NULL REFERENCES usuario(id_usuario) ON DELETE CASCADE,
        nombre TEXT NOT NULL,
        fecha_nacimiento TEXT,
        vereda TEXT
      )''');

    await db.execute('''
      CREATE TABLE medicamento (
        id_medicamento INTEGER PRIMARY KEY AUTOINCREMENT,
        nombre TEXT NOT NULL,
        concentracion TEXT,
        presentacion TEXT,
        via_administracion TEXT
      )''');

    await db.execute('''
      CREATE TABLE tratamiento (
        id_tratamiento INTEGER PRIMARY KEY AUTOINCREMENT,
        id_adulto INTEGER NOT NULL REFERENCES adulto_mayor(id_adulto) ON DELETE CASCADE,
        id_medicamento INTEGER NOT NULL REFERENCES medicamento(id_medicamento),
        cantidad_por_toma TEXT NOT NULL,
        fecha_inicio TEXT NOT NULL,
        notas TEXT
      )''');

    await db.execute('''
      CREATE TABLE recordatorio (
        id_recordatorio INTEGER PRIMARY KEY AUTOINCREMENT,
        id_tratamiento INTEGER NOT NULL REFERENCES tratamiento(id_tratamiento) ON DELETE CASCADE,
        hora TEXT NOT NULL,              -- 'HH:mm'
        dias TEXT NOT NULL,              -- '1,2,3,4,5,6,7' (1 = lunes)
        activo INTEGER NOT NULL DEFAULT 1,
        notificar INTEGER NOT NULL DEFAULT 1
      )''');

    await db.execute('''
      CREATE TABLE historial (
        id_historial INTEGER PRIMARY KEY AUTOINCREMENT,
        id_recordatorio INTEGER NOT NULL REFERENCES recordatorio(id_recordatorio) ON DELETE CASCADE,
        fecha_programada TEXT NOT NULL,  -- ISO 8601
        fecha_toma TEXT,
        estado TEXT NOT NULL             -- tomada | noTomada | pospuesta
      )''');

    if (AppConstants.sembrarDatosDemo) await _sembrarDemo(db);
  }

  /// Datos de ejemplo para poder demostrar el prototipo.
  static Future<void> _sembrarDemo(Database db) async {
    final idUsuario = await db.insert('usuario', {
      'nombre': 'María',
      'usuario': 'maria',
      'clave_hash': Seguridad.hash('maria123'),
      'pin_hash': Seguridad.hash('1234'),
    });
    final idAdulto = await db.insert(
        'adulto_mayor', {'id_usuario': idUsuario, 'nombre': 'María'});

    final inicio = DateTime.now().subtract(const Duration(days: 7));
    final datos = <(String, String, List<String>)>[
      ('Losartán', '50 mg', ['08:00']),
      ('Metformina', '500 mg', ['07:30', '20:00']),
      ('Atorvastatina', '20 mg', ['21:00']),
    ];

    final idsRecordatorio = <String, int>{};
    for (final (nombre, conc, horas) in datos) {
      final idMed = await db.insert('medicamento', {
        'nombre': nombre,
        'concentracion': conc,
        'presentacion': 'Tableta',
        'via_administracion': 'Oral',
      });
      final idTrat = await db.insert('tratamiento', {
        'id_adulto': idAdulto,
        'id_medicamento': idMed,
        'cantidad_por_toma': '1 tableta',
        'fecha_inicio': inicio.toIso8601String(),
      });
      for (final h in horas) {
        idsRecordatorio['$nombre|$h'] = await db.insert('recordatorio', {
          'id_tratamiento': idTrat,
          'hora': h,
          'dias': '1,2,3,4,5,6,7',
          'activo': 1,
          'notificar': 1,
        });
      }
    }

    // Historial de ayer, para que la pantalla "Historial de tomas" tenga datos.
    final ayer = DateTime.now().subtract(const Duration(days: 1));
    Future<void> registrar(String clave, int h, int m, EstadoToma estado,
        {int? hToma, int? mToma}) async {
      await db.insert('historial', {
        'id_recordatorio': idsRecordatorio[clave],
        'fecha_programada':
            DateTime(ayer.year, ayer.month, ayer.day, h, m).toIso8601String(),
        'fecha_toma': hToma == null
            ? null
            : DateTime(ayer.year, ayer.month, ayer.day, hToma, mToma ?? 0)
                .toIso8601String(),
        'estado': estado.name,
      });
    }

    await registrar('Losartán|08:00', 8, 0, EstadoToma.tomada, hToma: 8, mToma: 3);
    await registrar('Metformina|07:30', 7, 30, EstadoToma.tomada, hToma: 7, mToma: 22);
    await registrar('Metformina|20:00', 20, 0, EstadoToma.noTomada);
    await registrar('Atorvastatina|21:00', 21, 0, EstadoToma.tomada, hToma: 21, mToma: 5);
  }
}
