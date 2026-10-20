import 'package:flutter_test/flutter_test.dart';
import 'package:gestao_academica/core/errors/app_exception.dart';
import 'package:gestao_academica/features/atividades/domain/atividade.dart';
import 'package:gestao_academica/features/avaliacoes/domain/avaliacao.dart';
import 'package:gestao_academica/features/configuracoes/domain/configuracao.dart';
import 'package:gestao_academica/features/disciplinas/domain/disciplina.dart';
import 'package:gestao_academica/features/periodos/domain/periodo_letivo.dart';

void main() {
  final invalid = throwsA(isA<ValidationException>());
  test('período rejeita nome vazio e intervalo invertido', () {
    expect(
      () => PeriodoLetivo(
        nome: ' ',
        dataInicio: DateTime(2026),
        dataFim: DateTime(2026),
      ),
      invalid,
    );
    expect(
      () => PeriodoLetivo(
        nome: '2026',
        dataInicio: DateTime(2026, 12),
        dataFim: DateTime(2026),
      ),
      invalid,
    );
    final sameDay = PeriodoLetivo(
      nome: ' 2026 ',
      dataInicio: DateTime(2026, 1, 1, 20),
      dataFim: DateTime(2026, 1, 1, 8),
    );
    expect(sameDay.nome, '2026');
    expect(sameDay.dataInicio, sameDay.dataFim);
  });
  test('disciplina exige vínculo, nome, carga positiva e média válida', () {
    expect(() => Disciplina(periodoId: 0, nome: 'Mobile'), invalid);
    expect(() => Disciplina(periodoId: 1, nome: ''), invalid);
    expect(
      () => Disciplina(periodoId: 1, nome: 'Mobile', cargaHoraria: 0),
      invalid,
    );
    for (final grade in [-1.0, 11.0, double.nan, double.infinity]) {
      expect(
        () => Disciplina(periodoId: 1, nome: 'Mobile', mediaMinima: grade),
        invalid,
      );
    }
  });
  test('atividade vencida é atrasada apenas enquanto pendente', () {
    final due = DateTime(2026, 10, 20, 12);
    final activity = Atividade(
      disciplinaId: 1,
      titulo: 'Trabalho',
      dataEntrega: due,
    );
    expect(activity.atrasadaEm(due), isFalse);
    expect(activity.atrasadaEm(due.add(const Duration(seconds: 1))), isTrue);
    expect(
      activity.comConclusao(due).atrasadaEm(due.add(const Duration(days: 1))),
      isFalse,
    );
    expect(activity.comConclusao(due).comConclusao(null).dataConclusao, isNull);
    expect(
      () => Atividade(disciplinaId: 1, titulo: ' ', dataEntrega: due),
      invalid,
    );
    expect(
      () => Atividade(
        disciplinaId: 1,
        titulo: 'Tarefa',
        dataEntrega: due,
        concluida: true,
      ),
      invalid,
    );
  });
  test('avaliação valida peso e nota, inclusive valores não finitos', () {
    for (final weight in [0.0, -1.0, double.nan, double.infinity]) {
      expect(
        () => Avaliacao(
          disciplinaId: 1,
          titulo: 'Prova',
          dataAvaliacao: DateTime(2026),
          peso: weight,
        ),
        invalid,
      );
    }
    for (final grade in [-1.0, 10.1, double.nan, double.infinity]) {
      expect(
        () => Avaliacao(
          disciplinaId: 1,
          titulo: 'Prova',
          dataAvaliacao: DateTime(2026),
          nota: grade,
        ),
        invalid,
      );
    }
    expect(
      Avaliacao(
        disciplinaId: 1,
        titulo: 'Prova',
        dataAvaliacao: DateTime(2026),
      ).nota,
      isNull,
    );
    expect(
      Avaliacao(
        disciplinaId: 1,
        titulo: 'Prova',
        dataAvaliacao: DateTime(2026),
        nota: 0,
      ).nota,
      0,
    );
  });
  test('configuração aceita apenas antecedências previstas', () {
    expect(() => Configuracao(antecedenciaLembrete: 2), invalid);
    for (final hours in [1, 24, 72]) {
      expect(
        Configuracao(antecedenciaLembrete: hours).antecedenciaLembrete,
        hours,
      );
    }
  });
}
