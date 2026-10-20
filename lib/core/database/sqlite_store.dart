import 'package:sqflite/sqflite.dart';

import '../errors/app_exception.dart';
import 'app_database.dart';

// Infraestrutura compartilhada; SQL e mapeamento permanecem na camada de dados.
class SqliteStore {
  const SqliteStore(this.database);
  final AppDatabase database;

  Future<T> read<T>(Future<T> Function(Database db) action) async {
    try {
      return await action(await database.database);
    } on DatabaseException {
      throw const PersistenceException(
        'Não foi possível acessar os dados. Confira os registros vinculados e tente novamente.',
      );
    }
  }

  Future<int> save(String table, int? id, Map<String, Object?> values) =>
      read((db) => writeRecord(db, table, id, values));

  Future<void> delete(String table, int id) => read((db) async {
    final count = await db.delete(table, where: 'id = ?', whereArgs: [id]);
    if (count == 0) {
      throw const PersistenceException('Registro não encontrado.');
    }
  });

  static Future<int> writeRecord(
    DatabaseExecutor db,
    String table,
    int? id,
    Map<String, Object?> values,
  ) async {
    if (id == null) return db.insert(table, values);
    final count = await db.update(
      table,
      values,
      where: 'id = ?',
      whereArgs: [id],
    );
    if (count == 0) {
      throw const PersistenceException('Registro não encontrado.');
    }
    return id;
  }
}
