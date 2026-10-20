import '../../../core/database/sqlite_store.dart';
import '../domain/atividade.dart';

class AtividadeRepository {
  const AtividadeRepository(this.store);
  final SqliteStore store;

  Future<List<Atividade>> listar(int disciplinaId) => store.read((db) async {
    final rows = await db.query(
      'atividades',
      where: 'disciplina_id = ?',
      whereArgs: [disciplinaId],
      orderBy: 'data_entrega, id',
    );
    return rows
        .map(
          (row) => Atividade(
            id: row['id'] as int,
            disciplinaId: row['disciplina_id'] as int,
            titulo: row['titulo'] as String,
            descricao: row['descricao'] as String,
            tipo: TipoAtividade.values.byName(row['tipo'] as String),
            dataEntrega: DateTime.fromMillisecondsSinceEpoch(
              row['data_entrega'] as int,
              isUtc: true,
            ).toLocal(),
            prioridade: Prioridade.values.byName(row['prioridade'] as String),
            concluida: row['concluida'] == 1,
            dataConclusao: row['data_conclusao'] == null
                ? null
                : DateTime.fromMillisecondsSinceEpoch(
                    row['data_conclusao'] as int,
                    isUtc: true,
                  ).toLocal(),
          ),
        )
        .toList();
  });

  Future<int> salvar(Atividade value) => store.save('atividades', value.id, {
    'disciplina_id': value.disciplinaId,
    'titulo': value.titulo,
    'descricao': value.descricao,
    'tipo': value.tipo.name,
    'data_entrega': value.dataEntrega.toUtc().millisecondsSinceEpoch,
    'prioridade': value.prioridade.name,
    'concluida': value.concluida ? 1 : 0,
    'data_conclusao': value.dataConclusao?.toUtc().millisecondsSinceEpoch,
  });

  Future<void> excluir(int id) => store.delete('atividades', id);
}
