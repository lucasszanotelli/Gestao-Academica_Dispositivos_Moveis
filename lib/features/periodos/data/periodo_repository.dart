import '../../../core/database/sqlite_store.dart';
import '../../../core/errors/app_exception.dart';
import '../../../core/utils/validation.dart';
import '../domain/periodo_letivo.dart';

class PeriodoRepository {
  const PeriodoRepository(this.store);
  final SqliteStore store;

  Future<List<PeriodoLetivo>> listar() => store.read((db) async {
    final rows = await db.query(
      'periodos',
      orderBy: 'data_inicio DESC, id DESC',
    );
    return rows.map(_fromRow).toList();
  });

  Future<PeriodoLetivo?> ativo() => store.read((db) async {
    final rows = await db.query('periodos', where: 'ativo = 1', limit: 1);
    return rows.isEmpty ? null : _fromRow(rows.first);
  });

  Future<int> salvar(PeriodoLetivo value) => store.read(
    (db) => db.transaction((tx) async {
      if (value.ativo) {
        await tx.update('periodos', {'ativo': 0}, where: 'ativo = 1');
      }
      return SqliteStore.writeRecord(tx, 'periodos', value.id, {
        'nome': value.nome,
        'data_inicio': encodeDate(value.dataInicio),
        'data_fim': encodeDate(value.dataFim),
        'ativo': value.ativo ? 1 : 0,
      });
    }),
  );

  Future<void> selecionarAtivo(int id) => store.read(
    (db) => db.transaction((tx) async {
      await tx.update('periodos', {'ativo': 0}, where: 'ativo = 1');
      final count = await tx.update(
        'periodos',
        {'ativo': 1},
        where: 'id = ?',
        whereArgs: [id],
      );
      if (count == 0) {
        throw const PersistenceException('Período não encontrado.');
      }
    }),
  );

  Future<int> contarDisciplinas(int id) => store.read((db) async {
    final rows = await db.rawQuery(
      'SELECT COUNT(*) AS total FROM disciplinas WHERE periodo_id = ?',
      [id],
    );
    return rows.first['total'] as int;
  });

  Future<void> excluir(int id, {bool confirmarDadosVinculados = false}) =>
      store.read(
        (db) => db.transaction((tx) async {
          final linked = await tx.query(
            'disciplinas',
            columns: ['id'],
            where: 'periodo_id = ?',
            whereArgs: [id],
            limit: 1,
          );
          if (linked.isNotEmpty && !confirmarDadosVinculados) {
            throw const ValidationException(
              'Confirme a remoção das disciplinas, atividades e avaliações deste período.',
            );
          }
          final count = await tx.delete(
            'periodos',
            where: 'id = ?',
            whereArgs: [id],
          );
          if (count == 0) {
            throw const PersistenceException('Período não encontrado.');
          }
        }),
      );

  PeriodoLetivo _fromRow(Map<String, Object?> row) => PeriodoLetivo(
    id: row['id'] as int,
    nome: row['nome'] as String,
    dataInicio: DateTime.parse(row['data_inicio'] as String),
    dataFim: DateTime.parse(row['data_fim'] as String),
    ativo: row['ativo'] == 1,
  );
}
