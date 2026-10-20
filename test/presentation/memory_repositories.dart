// Repositórios controlados apenas para testes de interface.
// Persistência e cascatas reais são verificadas em data/repositories_test.dart.
import 'package:flutter_test/flutter_test.dart';
import 'package:gestao_academica/features/periodos/data/periodo_repository.dart';
import 'package:gestao_academica/features/periodos/domain/periodo_letivo.dart';
import 'package:gestao_academica/features/disciplinas/data/disciplina_repository.dart';
import 'package:gestao_academica/features/disciplinas/domain/disciplina.dart';
import 'package:gestao_academica/features/atividades/data/atividade_repository.dart';
import 'package:gestao_academica/features/atividades/domain/atividade.dart';
import 'package:gestao_academica/features/avaliacoes/data/avaliacao_repository.dart';
import 'package:gestao_academica/features/avaliacoes/domain/avaliacao.dart';

class MemoryPeriodos extends Fake implements PeriodoRepository {
  final items = <int, PeriodoLetivo>{};
  int next = 1;
  @override
  Future<List<PeriodoLetivo>> listar() async => items.values.toList();
  @override
  Future<PeriodoLetivo?> ativo() async =>
      items.values.where((p) => p.ativo).firstOrNull;
  @override
  Future<int> salvar(PeriodoLetivo p) async {
    final id = p.id ?? next++;
    if (p.ativo) {
      for (final old in items.values.toList()) {
        items[old.id!] = PeriodoLetivo(
          id: old.id,
          nome: old.nome,
          dataInicio: old.dataInicio,
          dataFim: old.dataFim,
        );
      }
    }
    items[id] = PeriodoLetivo(
      id: id,
      nome: p.nome,
      dataInicio: p.dataInicio,
      dataFim: p.dataFim,
      ativo: p.ativo,
    );
    return id;
  }

  @override
  Future<void> selecionarAtivo(int id) async {
    final p = items[id]!;
    await salvar(
      PeriodoLetivo(
        id: id,
        nome: p.nome,
        dataInicio: p.dataInicio,
        dataFim: p.dataFim,
        ativo: true,
      ),
    );
  }
}

class MemoryDisciplinas extends Fake implements DisciplinaRepository {
  final items = <int, Disciplina>{};
  int next = 1;
  @override
  Future<List<Disciplina>> listar(int id) async =>
      items.values.where((d) => d.periodoId == id).toList();
  @override
  Future<Disciplina?> buscar(int id) async => items[id];
  @override
  Future<int> salvar(Disciplina d) async {
    final id = d.id ?? next++;
    items[id] = Disciplina(
      id: id,
      periodoId: d.periodoId,
      nome: d.nome,
      professor: d.professor,
      cargaHoraria: d.cargaHoraria,
      cor: d.cor,
      mediaMinima: d.mediaMinima,
    );
    return id;
  }
}

class MemoryAtividades extends Fake implements AtividadeRepository {
  final items = <int, Atividade>{};
  int next = 1;
  @override
  Future<List<Atividade>> listar(int id) async =>
      items.values.where((a) => a.disciplinaId == id).toList();
  @override
  Future<int> salvar(Atividade a) async {
    final id = a.id ?? next++;
    items[id] = Atividade(
      id: id,
      disciplinaId: a.disciplinaId,
      titulo: a.titulo,
      descricao: a.descricao,
      tipo: a.tipo,
      dataEntrega: a.dataEntrega,
      prioridade: a.prioridade,
      concluida: a.concluida,
      dataConclusao: a.dataConclusao,
    );
    return id;
  }

  @override
  Future<void> excluir(int id) async {
    items.remove(id);
  }
}

class MemoryAvaliacoes extends Fake implements AvaliacaoRepository {
  final items = <int, Avaliacao>{};
  int next = 1;
  @override
  Future<List<Avaliacao>> listar(int id) async =>
      items.values.where((a) => a.disciplinaId == id).toList();
  @override
  Future<int> salvar(Avaliacao a) async {
    final id = a.id ?? next++;
    items[id] = Avaliacao(
      id: id,
      disciplinaId: a.disciplinaId,
      titulo: a.titulo,
      tipo: a.tipo,
      dataAvaliacao: a.dataAvaliacao,
      peso: a.peso,
      nota: a.nota,
    );
    return id;
  }

  @override
  Future<void> excluir(int id) async {
    items.remove(id);
  }
}
