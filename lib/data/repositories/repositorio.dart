import '../database.dart';

/// Clase abstracta genérica: define el CRUD común (abstracción).
/// Cada repositorio concreto hereda de ella y sólo indica cómo convertir
/// objetos <-> filas de SQLite (herencia + polimorfismo).
abstract class Repositorio<T> {
  String get tabla;
  String get columnaId;

  int? idDe(T objeto);
  Map<String, Object?> aMapa(T objeto);
  T desdeMapa(Map<String, Object?> fila);

  Future<int> insertar(T objeto) async {
    final db = await AppDatabase.instance;
    return db.insert(tabla, aMapa(objeto)..remove(columnaId));
  }

  Future<List<T>> listar() async {
    final db = await AppDatabase.instance;
    final filas = await db.query(tabla);
    return filas.map(desdeMapa).toList();
  }

  Future<int> actualizar(T objeto) async {
    final db = await AppDatabase.instance;
    return db.update(tabla, aMapa(objeto),
        where: '$columnaId = ?', whereArgs: [idDe(objeto)]);
  }

  Future<int> eliminar(int id) async {
    final db = await AppDatabase.instance;
    return db.delete(tabla, where: '$columnaId = ?', whereArgs: [id]);
  }
}
