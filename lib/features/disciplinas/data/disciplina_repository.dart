import '../../../core/database/sqlite_store.dart';
import '../domain/disciplina.dart';

class DisciplinaRepository {
  const DisciplinaRepository(this.store);
  final SqliteStore store;

  Future<List<Disciplina>> listar(int periodoId) => store.read((db) async {
    final rows = await db.query(
      'disciplinas',
      where: 'periodo_id = ?',
      whereArgs: [periodoId],
      orderBy: 'nome COLLATE NOCASE, id',
    );
    return rows.map(_fromRow).toList();
  });

  Future<Disciplina?> buscar(int id) => store.read((db) async {
    final rows = await db.query(
      'disciplinas',
      where: 'id = ?',
      whereArgs: [id],
    );
    return rows.isEmpty ? null : _fromRow(rows.single);
  });

  Future<int> salvar(Disciplina value) => store.save('disciplinas', value.id, {
    'periodo_id': value.periodoId,
    'nome': value.nome,
    'professor': value.professor,
    'carga_horaria': value.cargaHoraria,
    'cor': value.cor,
    'media_minima': value.mediaMinima,
  });

  Future<void> excluir(int id) => store.delete('disciplinas', id);

  Disciplina _fromRow(Map<String, Object?> row) => Disciplina(
    id: row['id'] as int,
    periodoId: row['periodo_id'] as int,
    nome: row['nome'] as String,
    professor: row['professor'] as String?,
    cargaHoraria: row['carga_horaria'] as int?,
    cor: row['cor'] as int,
    mediaMinima: (row['media_minima'] as num).toDouble(),
  );
}
