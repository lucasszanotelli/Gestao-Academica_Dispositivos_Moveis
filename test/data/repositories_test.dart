import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:gestao_academica/core/database/app_database.dart';
import 'package:gestao_academica/core/database/sqlite_store.dart';
import 'package:gestao_academica/core/errors/app_exception.dart';
import 'package:gestao_academica/features/atividades/data/atividade_repository.dart';
import 'package:gestao_academica/features/atividades/domain/atividade.dart';
import 'package:gestao_academica/features/avaliacoes/data/avaliacao_repository.dart';
import 'package:gestao_academica/features/avaliacoes/domain/avaliacao.dart';
import 'package:gestao_academica/features/configuracoes/data/configuracao_repository.dart';
import 'package:gestao_academica/features/configuracoes/domain/configuracao.dart';
import 'package:gestao_academica/features/disciplinas/data/disciplina_repository.dart';
import 'package:gestao_academica/features/disciplinas/domain/disciplina.dart';
import 'package:gestao_academica/features/periodos/data/periodo_repository.dart';
import 'package:gestao_academica/features/periodos/domain/periodo_letivo.dart';

void main() {
  sqfliteFfiInit();
  late AppDatabase database;
  late PeriodoRepository periodos;
  late DisciplinaRepository disciplinas;
  late AtividadeRepository atividades;
  late AvaliacaoRepository avaliacoes;
  late ConfiguracaoRepository configuracoes;

  setUp(() {
    database = AppDatabase(
      factory: databaseFactoryFfi,
      databasePath: inMemoryDatabasePath,
    );
    final store = SqliteStore(database);
    periodos = PeriodoRepository(store);
    disciplinas = DisciplinaRepository(store);
    atividades = AtividadeRepository(store);
    avaliacoes = AvaliacaoRepository(store);
    configuracoes = ConfiguracaoRepository(store);
  });
  tearDown(() => database.close());

  Future<int> addPeriodo({String nome = '2026.2', bool ativo = true}) =>
      periodos.salvar(
        PeriodoLetivo(
          nome: nome,
          dataInicio: DateTime(2026, 8, 1),
          dataFim: DateTime(2026, 12, 20),
          ativo: ativo,
        ),
      );
  Future<int> addDisciplina(int periodoId) => disciplinas.salvar(
    Disciplina(
      periodoId: periodoId,
      nome: 'Programação',
      professor: 'Ana',
      cargaHoraria: 60,
    ),
  );

  test('banco vazio contém apenas preferências padrão', () async {
    expect(await periodos.listar(), isEmpty);
    expect(await periodos.ativo(), isNull);
    final settings = await configuracoes.carregar();
    expect(settings.tema, TemaApp.automatico);
    expect(settings.notificacoesAtivas, isFalse);
    final db = await database.database;
    expect((await db.rawQuery('PRAGMA foreign_keys')).first.values.single, 1);
    expect((await db.rawQuery('PRAGMA user_version')).first.values.single, 1);
  });

  test('aberturas concorrentes compartilham a conexão', () async {
    final connections = await Future.wait([
      database.database,
      database.database,
    ]);
    expect(identical(connections.first, connections.last), isTrue);
  });

  test('cadastra, consulta, altera e exclui período sem vínculos', () async {
    final id = await addPeriodo();
    expect((await periodos.ativo())!.id, id);
    await periodos.salvar(
      PeriodoLetivo(
        id: id,
        nome: 'Semestre 2',
        dataInicio: DateTime(2026, 8),
        dataFim: DateTime(2026, 12),
        ativo: true,
      ),
    );
    expect((await periodos.listar()).single.nome, 'Semestre 2');
    await periodos.excluir(id);
    expect(await periodos.ativo(), isNull);
  });

  test('troca de período ativo mantém apenas um ativo', () async {
    final first = await addPeriodo();
    final second = await addPeriodo(nome: '2027.1');
    expect((await periodos.ativo())!.id, second);
    await periodos.selecionarAtivo(first);
    expect((await periodos.ativo())!.id, first);
    expect((await periodos.listar()).where((p) => p.ativo).length, 1);
  });

  test('ativação e edição inexistentes não desativam período atual', () async {
    final id = await addPeriodo();
    await expectLater(
      periodos.selecionarAtivo(999),
      throwsA(isA<PersistenceException>()),
    );
    await expectLater(
      periodos.salvar(
        PeriodoLetivo(
          id: 999,
          nome: 'Inválido',
          dataInicio: DateTime(2026),
          dataFim: DateTime(2026),
          ativo: true,
        ),
      ),
      throwsA(isA<PersistenceException>()),
    );
    expect((await periodos.ativo())!.id, id);
  });

  test('disciplinas permanecem isoladas por período', () async {
    final first = await addPeriodo();
    final second = await addPeriodo(nome: '2027.1', ativo: false);
    final id = await addDisciplina(first);
    expect((await disciplinas.listar(first)).single.id, id);
    expect(await disciplinas.listar(second), isEmpty);
    await disciplinas.salvar(
      Disciplina(id: id, periodoId: first, nome: 'Mobile', mediaMinima: 7),
    );
    expect((await disciplinas.listar(first)).single.mediaMinima, 7);
  });

  test('chave estrangeira rejeita disciplina e compromissos órfãos', () async {
    await expectLater(addDisciplina(999), throwsA(isA<PersistenceException>()));
    await expectLater(
      atividades.salvar(
        Atividade(
          disciplinaId: 999,
          titulo: 'Trabalho',
          dataEntrega: DateTime(2026),
        ),
      ),
      throwsA(isA<PersistenceException>()),
    );
    await expectLater(
      avaliacoes.salvar(
        Avaliacao(
          disciplinaId: 999,
          titulo: 'Prova',
          dataAvaliacao: DateTime(2026),
        ),
      ),
      throwsA(isA<PersistenceException>()),
    );
  });

  test(
    'atividade mantém dados, ordem cronológica, conclusão e reabertura',
    () async {
      final disciplinaId = await addDisciplina(await addPeriodo());
      final instante = DateTime.parse('2026-10-21T14:30:00-03:00');
      final id = await atividades.salvar(
        Atividade(
          disciplinaId: disciplinaId,
          titulo: 'Entrega',
          descricao: 'Capítulo 1',
          tipo: TipoAtividade.leitura,
          prioridade: Prioridade.alta,
          dataEntrega: instante,
        ),
      );
      await atividades.salvar(
        Atividade(
          disciplinaId: disciplinaId,
          titulo: 'Antes',
          dataEntrega: instante.subtract(const Duration(days: 1)),
        ),
      );
      final list = await atividades.listar(disciplinaId);
      expect(list.first.titulo, 'Antes');
      final original = list.last;
      expect(original.dataEntrega.isAtSameMomentAs(instante), isTrue);
      expect(original.descricao, 'Capítulo 1');
      expect(original.prioridade, Prioridade.alta);
      expect(original.tipo, TipoAtividade.leitura);
      await atividades.salvar(original.comConclusao(instante));
      expect(
        (await atividades.listar(disciplinaId)).last.dataConclusao!
            .isAtSameMomentAs(instante),
        isTrue,
      );
      await atividades.salvar(original.comConclusao(null));
      expect((await atividades.listar(disciplinaId)).last.concluida, isFalse);
      await atividades.excluir(id);
      expect((await atividades.listar(disciplinaId)).length, 1);
    },
  );

  test('avaliação permite nota ausente, registro e edição posterior', () async {
    final disciplinaId = await addDisciplina(await addPeriodo());
    final data = DateTime(2026, 11, 10, 9);
    final id = await avaliacoes.salvar(
      Avaliacao(
        disciplinaId: disciplinaId,
        titulo: 'Prova',
        dataAvaliacao: data,
        peso: 2,
      ),
    );
    expect((await avaliacoes.listar(disciplinaId)).single.nota, isNull);
    await avaliacoes.salvar(
      Avaliacao(
        id: id,
        disciplinaId: disciplinaId,
        titulo: 'Prova',
        dataAvaliacao: data,
        peso: 2,
        nota: 8.5,
      ),
    );
    final saved = (await avaliacoes.listar(disciplinaId)).single;
    expect(saved.nota, 8.5);
    expect(saved.peso, 2);
    expect(saved.dataAvaliacao, data);
    await avaliacoes.excluir(id);
    expect(await avaliacoes.listar(disciplinaId), isEmpty);
  });

  test(
    'exclusão de período exige confirmação e remove todos os vínculos',
    () async {
      final periodoId = await addPeriodo();
      final disciplinaId = await addDisciplina(periodoId);
      await atividades.salvar(
        Atividade(
          disciplinaId: disciplinaId,
          titulo: 'Tarefa',
          dataEntrega: DateTime(2026),
        ),
      );
      await avaliacoes.salvar(
        Avaliacao(
          disciplinaId: disciplinaId,
          titulo: 'Prova',
          dataAvaliacao: DateTime(2026),
        ),
      );
      expect(await periodos.contarDisciplinas(periodoId), 1);
      await expectLater(
        periodos.excluir(periodoId),
        throwsA(isA<ValidationException>()),
      );
      expect(await periodos.listar(), hasLength(1));
      await periodos.excluir(periodoId, confirmarDadosVinculados: true);
      expect(await disciplinas.listar(periodoId), isEmpty);
      expect(await atividades.listar(disciplinaId), isEmpty);
      expect(await avaliacoes.listar(disciplinaId), isEmpty);
    },
  );

  test(
    'exclusão de disciplina preserva período e remove compromissos',
    () async {
      final periodoId = await addPeriodo();
      final disciplinaId = await addDisciplina(periodoId);
      await atividades.salvar(
        Atividade(
          disciplinaId: disciplinaId,
          titulo: 'Tarefa',
          dataEntrega: DateTime(2026),
        ),
      );
      await avaliacoes.salvar(
        Avaliacao(
          disciplinaId: disciplinaId,
          titulo: 'Prova',
          dataAvaliacao: DateTime(2026),
        ),
      );
      await disciplinas.excluir(disciplinaId);
      expect(await periodos.listar(), hasLength(1));
      expect(await atividades.listar(disciplinaId), isEmpty);
      expect(await avaliacoes.listar(disciplinaId), isEmpty);
    },
  );

  test('SQLite também impede dois períodos ativos e notas inválidas', () async {
    await addPeriodo();
    final second = await addPeriodo(nome: '2027', ativo: false);
    final db = await database.database;
    await expectLater(
      db.update('periodos', {'ativo': 1}, where: 'id = ?', whereArgs: [second]),
      throwsA(isA<DatabaseException>()),
    );
    final disciplinaId = await addDisciplina(second);
    final id = await avaliacoes.salvar(
      Avaliacao(
        disciplinaId: disciplinaId,
        titulo: 'Prova',
        dataAvaliacao: DateTime(2026),
      ),
    );
    await expectLater(
      db.update('avaliacoes', {'nota': 11}, where: 'id = ?', whereArgs: [id]),
      throwsA(isA<DatabaseException>()),
    );
  });

  test(
    'dados e preferências permanecem após fechar e reabrir arquivo',
    () async {
      final directory = await Directory.systemTemp.createTemp('organiza_test_');
      final file = '${directory.path}/academico.db';
      await database.close();
      database = AppDatabase(factory: databaseFactoryFfi, databasePath: file);
      final store = SqliteStore(database);
      final periodoId = await PeriodoRepository(store).salvar(
        PeriodoLetivo(
          nome: 'Persistente',
          dataInicio: DateTime(2026),
          dataFim: DateTime(2026),
          ativo: true,
        ),
      );
      final disciplinaId = await DisciplinaRepository(store)
          .salvar(Disciplina(periodoId: periodoId, nome: 'Mobile'));
      await AtividadeRepository(store).salvar(
        Atividade(
          disciplinaId: disciplinaId,
          titulo: 'Entrega',
          dataEntrega: DateTime(2026, 11),
        ),
      );
      await AvaliacaoRepository(store).salvar(
        Avaliacao(
          disciplinaId: disciplinaId,
          titulo: 'Prova',
          dataAvaliacao: DateTime(2026, 11),
          nota: 7,
        ),
      );
      await ConfiguracaoRepository(store).salvar(
        Configuracao(
          nomeUsuario: 'Lucas',
          tema: TemaApp.escuro,
          notificacoesAtivas: true,
          antecedenciaLembrete: 72,
        ),
      );
      await database.close();
      database = AppDatabase(factory: databaseFactoryFfi, databasePath: file);
      try {
        final reopened = SqliteStore(database);
        expect(
          (await PeriodoRepository(reopened).ativo())!.nome,
          'Persistente',
        );
        expect(
          (await DisciplinaRepository(reopened).listar(periodoId)).single.nome,
          'Mobile',
        );
        expect(
          (await AtividadeRepository(reopened).listar(disciplinaId))
              .single
              .titulo,
          'Entrega',
        );
        expect(
          (await AvaliacaoRepository(reopened).listar(disciplinaId))
              .single
              .nota,
          7,
        );
        final settings = await ConfiguracaoRepository(reopened).carregar();
        expect(settings.nomeUsuario, 'Lucas');
        expect(settings.tema, TemaApp.escuro);
        expect(settings.notificacoesAtivas, isTrue);
        expect(settings.antecedenciaLembrete, 72);
      } finally {
        await database.close();
        await directory.delete(recursive: true);
      }
    },
  );
}
