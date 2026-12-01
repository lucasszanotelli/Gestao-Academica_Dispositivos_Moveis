import 'package:path/path.dart' as path;
import 'package:sqflite/sqflite.dart';

import 'schema.dart';

class AppDatabase {
  AppDatabase({DatabaseFactory? factory, this.databasePath, this.databaseName})
    : _factory = factory ?? databaseFactory;

  final DatabaseFactory _factory;
  final String? databasePath;
  final String? databaseName;
  Future<Database>? _opening;

  // Compartilha inclusive a abertura em andamento, evitando condições de corrida.
  Future<Database> get database => _opening ??= _open();

  Future<Database> _open() async {
    try {
      final location =
          databasePath ??
          path.join(
            await _factory.getDatabasesPath(),
            databaseName ?? 'organiza_academico.db',
          );
      return await _factory.openDatabase(
        location,
        options: OpenDatabaseOptions(
          version: databaseVersion,
          onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
          onCreate: createSchema,
          onUpgrade: upgradeSchema,
        ),
      );
    } catch (_) {
      _opening = null;
      rethrow;
    }
  }

  Future<void> close() async {
    final opening = _opening;
    if (opening == null) return;
    _opening = null;
    await (await opening).close();
  }
}
