import '../../../core/database/sqlite_store.dart';
import '../../perfil/domain/coeficiente_rendimento.dart';
import '../domain/configuracao.dart';

class ConfiguracaoRepository {
  const ConfiguracaoRepository(this.store);
  final SqliteStore store;

  Future<Configuracao> carregar() => store.read((db) async {
    final row = (await db.query('configuracoes', where: 'id = 1')).single;
    return Configuracao(
      nomeUsuario: row['nome_usuario'] as String,
      dataNascimento: row['data_nascimento'] == null
          ? null
          : DateTime.parse(row['data_nascimento'] as String),
      instituicao: row['instituicao'] as String,
      tema: TemaApp.values.byName(row['tema'] as String),
      notificacoesAtivas: row['notificacoes_ativas'] == 1,
      antecedenciaLembrete: row['antecedencia_lembrete'] as int,
    );
  });

  Future<EscalaCr> carregarEscalaCr() => store.read((db) async {
    final row = (await db.query(
      'configuracoes',
      columns: ['escala_cr'],
      where: 'id = 1',
    )).single;
    return EscalaCr.values.firstWhere(
      (escala) => escala.maximo == row['escala_cr'],
    );
  });

  Future<void> salvarEscalaCr(EscalaCr escala) async {
    await store.save('configuracoes', 1, {'escala_cr': escala.maximo});
  }

  Future<void> salvar(Configuracao value) async {
    await store.save('configuracoes', 1, {
      'nome_usuario': value.nomeUsuario,
      'data_nascimento': value.dataNascimento == null
          ? null
          : '${value.dataNascimento!.year.toString().padLeft(4, '0')}-${value.dataNascimento!.month.toString().padLeft(2, '0')}-${value.dataNascimento!.day.toString().padLeft(2, '0')}',
      'instituicao': value.instituicao,
      'tema': value.tema.name,
      'notificacoes_ativas': value.notificacoesAtivas ? 1 : 0,
      'antecedencia_lembrete': value.antecedenciaLembrete,
    });
  }
}
