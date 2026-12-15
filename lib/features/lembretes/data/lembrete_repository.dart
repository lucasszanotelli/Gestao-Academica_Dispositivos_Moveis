import '../../../core/database/sqlite_store.dart';
import '../domain/lembrete.dart';

class LembreteRepository {
  const LembreteRepository(this.store);
  final SqliteStore store;

  Future<List<Lembrete>> futuros(Duration antecedencia) =>
      store.read((db) async {
        final corte = DateTime.now().add(antecedencia).millisecondsSinceEpoch;
        final rows = await db.rawQuery(
          '''
      SELECT a.id, a.titulo, d.nome AS disciplina, a.data_entrega AS compromisso,
             0 AS avaliacao
      FROM atividades a INNER JOIN disciplinas d ON d.id = a.disciplina_id
      WHERE a.concluida = 0 AND a.data_entrega > ?
      UNION ALL
      SELECT a.id, a.titulo, d.nome AS disciplina, a.data_avaliacao AS compromisso,
             1 AS avaliacao
      FROM avaliacoes a INNER JOIN disciplinas d ON d.id = a.disciplina_id
      WHERE a.nota IS NULL AND a.data_avaliacao > ?
      ''',
          [corte, corte],
        );
        return [
          for (final row in rows)
            Lembrete(
              idRegistro: row['id'] as int,
              avaliacao: row['avaliacao'] == 1,
              titulo: row['titulo'] as String,
              disciplina: row['disciplina'] as String,
              compromisso: DateTime.fromMillisecondsSinceEpoch(
                row['compromisso'] as int,
                isUtc: true,
              ),
              antecedencia: antecedencia,
            ),
        ];
      });
}
