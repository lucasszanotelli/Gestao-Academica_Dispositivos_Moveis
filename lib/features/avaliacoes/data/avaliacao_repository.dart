import '../../../core/database/sqlite_store.dart';
import '../domain/avaliacao.dart';

class AvaliacaoRepository {
  const AvaliacaoRepository(this.store);
  final SqliteStore store;

  Future<List<Avaliacao>> listar(int disciplinaId) => store.read((db) async {
    final rows = await db.query(
      'avaliacoes',
      where: 'disciplina_id = ?',
      whereArgs: [disciplinaId],
      orderBy: 'data_avaliacao, id',
    );
    return rows
        .map(
          (row) => Avaliacao(
            id: row['id'] as int,
            disciplinaId: row['disciplina_id'] as int,
            titulo: row['titulo'] as String,
            tipo: TipoAvaliacao.values.byName(row['tipo'] as String),
            dataAvaliacao: DateTime.fromMillisecondsSinceEpoch(
              row['data_avaliacao'] as int,
              isUtc: true,
            ).toLocal(),
            peso: (row['peso'] as num).toDouble(),
            nota: (row['nota'] as num?)?.toDouble(),
          ),
        )
        .toList();
  });

  Future<int> salvar(Avaliacao value) => store.save('avaliacoes', value.id, {
    'disciplina_id': value.disciplinaId,
    'titulo': value.titulo,
    'tipo': value.tipo.name,
    'data_avaliacao': value.dataAvaliacao.toUtc().millisecondsSinceEpoch,
    'peso': value.peso,
    'nota': value.nota,
  });

  Future<void> excluir(int id) => store.delete('avaliacoes', id);
}
