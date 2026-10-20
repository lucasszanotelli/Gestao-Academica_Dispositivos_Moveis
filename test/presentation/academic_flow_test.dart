import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gestao_academica/app/app.dart';
import 'package:gestao_academica/app/providers.dart';

import '../widget_test.dart' show TestSettingsController;
import 'memory_repositories.dart';

import 'package:gestao_academica/features/periodos/domain/periodo_letivo.dart';
import 'package:gestao_academica/features/disciplinas/domain/disciplina.dart';
import 'package:gestao_academica/features/avaliacoes/presentation/avaliacao_form.dart';
import 'package:gestao_academica/core/widgets/academic_forms.dart';

late ProviderContainer container;
Future<void> settle(WidgetTester tester) => tester.pumpAndSettle();

Finder field(String label) => find.byWidgetPredicate(
  (w) => w is TextField && w.decoration?.labelText == label,
);
Future<void> enter(WidgetTester tester, String label, String value) async {
  await tester.ensureVisible(field(label));
  await tester.enterText(field(label), value);
}

Future<void> tapText(WidgetTester tester, String label) async {
  await tester.ensureVisible(find.text(label).last);
  await tester.tap(find.text(label).last);
  await settle(tester);
}

void main() {
  setUp(() {
    container = ProviderContainer(
      retry: (count, error) => null,
      overrides: [
        configuracaoProvider.overrideWith(TestSettingsController.new),
        periodoRepositoryProvider.overrideWithValue(MemoryPeriodos()),
        disciplinaRepositoryProvider.overrideWithValue(MemoryDisciplinas()),
        atividadeRepositoryProvider.overrideWithValue(MemoryAtividades()),
        avaliacaoRepositoryProvider.overrideWithValue(MemoryAvaliacoes()),
      ],
    );
  });
  tearDown(() => container.dispose());

  testWidgets('formulários, notas e atividades atualizam listas e resultados', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(480, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const GestaoAcademicaApp(),
      ),
    );
    await settle(tester);
    await tapText(tester, 'Períodos letivos');
    await tapText(tester, 'Novo período');
    await tapText(tester, 'Salvar');
    expect(find.text('Preencha este campo.'), findsOneWidget);
    await enter(tester, 'Nome do período', '2026.2');
    await tapText(tester, 'Salvar');
    expect(find.text('2026.2'), findsOneWidget);
    expect(
      (await container.read(periodoRepositoryProvider).ativo())!.nome,
      '2026.2',
    );
    await tester.tap(find.byTooltip('Voltar'));
    await settle(tester);
    expect(find.text('2026.2'), findsOneWidget);
    await tapText(tester, 'Disciplinas');
    await tapText(tester, 'Nova disciplina');
    await enter(tester, 'Nome da disciplina', 'Mobile');
    await enter(tester, 'Média mínima de aprovação', '11');
    await tapText(tester, 'Salvar');
    expect(find.text('Informe um valor entre 0 e 10.'), findsOneWidget);
    await enter(tester, 'Média mínima de aprovação', '7');
    await tapText(tester, 'Salvar');
    await tapText(tester, 'Mobile');
    expect(find.text('Sem notas registradas'), findsOneWidget);
    await tapText(tester, 'Nova avaliação');
    await enter(tester, 'Nome da avaliação', 'Prova 1');
    await enter(tester, 'Peso', '0');
    await enter(tester, 'Nota (opcional)', '12');
    await tapText(tester, 'Salvar');
    expect(find.text('Informe um peso maior que zero.'), findsOneWidget);
    expect(find.text('Informe um valor entre 0 e 10.'), findsOneWidget);
    await enter(tester, 'Peso', '2');
    await enter(tester, 'Nota (opcional)', '8,5');
    await tapText(tester, 'Salvar');
    expect(find.text('Média final • Aprovada'), findsOneWidget);
    expect(find.text('Média: 8,5 / 10'), findsOneWidget);
    await tapText(tester, 'Nova avaliação');
    await enter(tester, 'Nome da avaliação', 'Prova 2');
    await tapText(tester, 'Salvar');
    expect(find.text('Média parcial'), findsOneWidget);
    expect(find.text('Média final • Aprovada'), findsNothing);
    expect(find.text('Média: 8,5 / 10'), findsOneWidget);
    await tapText(tester, 'Prova 2');
    await enter(tester, 'Peso', '2');
    await enter(tester, 'Nota (opcional)', '5');
    await tapText(tester, 'Salvar');
    expect(find.text('Média final • Reprovada'), findsOneWidget);
    expect(find.text('Média: 6,75 / 10'), findsOneWidget);
    await tapText(tester, 'Prova 2');
    await enter(tester, 'Nota (opcional)', '');
    await tapText(tester, 'Salvar');
    expect(find.text('Média parcial'), findsOneWidget);
    expect(find.text('Média: 8,5 / 10'), findsOneWidget);
    await tester.tap(find.byTooltip('Voltar'));
    await settle(tester);
    await tapText(tester, 'Atividades');
    await tapText(tester, 'Nova atividade');
    await enter(tester, 'Título da atividade', 'Projeto Flutter');
    await enter(tester, 'Descrição (opcional)', 'Entrega final');
    await tapText(tester, 'Salvar');
    expect(find.text('Projeto Flutter'), findsOneWidget);
    await tapText(tester, 'Projeto Flutter');
    await enter(tester, 'Descrição (opcional)', 'Descrição revisada');
    await tapText(tester, 'Salvar');
    expect(find.textContaining('Descrição revisada'), findsOneWidget);
    await tester.tap(find.byTooltip('Ações do registro'));
    await settle(tester);
    await tapText(tester, 'Marcar como concluída');
    expect(find.textContaining('Concluída • Prioridade'), findsOneWidget);
    await tester.tap(find.byTooltip('Ações do registro'));
    await settle(tester);
    await tapText(tester, 'Reabrir atividade');
    expect(find.textContaining('Pendente • Prioridade'), findsOneWidget);
    await tester.tap(find.byTooltip('Ações do registro'));
    await settle(tester);
    await tapText(tester, 'Excluir');
    await tapText(tester, 'Cancelar');
    expect(find.text('Projeto Flutter'), findsOneWidget);
    await tester.tap(find.byTooltip('Ações do registro'));
    await settle(tester);
    await tapText(tester, 'Excluir');
    await tapText(tester, 'Excluir');
    expect(find.text('Projeto Flutter'), findsNothing);
    expect(tester.takeException(), isNull);
  });
  testWidgets(
    'troca de período atualiza disciplinas e histórico mantém vínculos',
    (tester) async {
      final periods = container.read(periodoRepositoryProvider);
      final courses = container.read(disciplinaRepositoryProvider);
      final first = await periods.salvar(
        PeriodoLetivo(
          nome: 'Anterior',
          dataInicio: DateTime(2025),
          dataFim: DateTime(2025, 12),
          ativo: true,
        ),
      );
      final second = await periods.salvar(
        PeriodoLetivo(
          nome: 'Atual',
          dataInicio: DateTime(2026),
          dataFim: DateTime(2026, 12),
        ),
      );
      await courses.salvar(Disciplina(periodoId: first, nome: 'Cálculo'));
      await courses.salvar(Disciplina(periodoId: second, nome: 'Mobile'));
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const GestaoAcademicaApp(),
        ),
      );
      await settle(tester);
      await tapText(tester, 'Disciplinas');
      expect(find.text('Cálculo'), findsOneWidget);
      expect(find.text('Mobile'), findsNothing);
      await tester.tap(find.byTooltip('Mais opções'));
      await settle(tester);
      await tapText(tester, 'Períodos letivos');
      await tester.tap(find.byTooltip('Ações do registro').last);
      await settle(tester);
      await tapText(tester, 'Selecionar como ativo');
      await tester.tap(find.byTooltip('Voltar'));
      await settle(tester);
      expect(find.text('Mobile'), findsOneWidget);
      expect(find.text('Cálculo'), findsNothing);
      await tester.tap(find.byTooltip('Mais opções'));
      await settle(tester);
      await tapText(tester, 'Períodos letivos');
      await tester.tap(find.text('Consultar disciplinas').first);
      await settle(tester);
      expect(find.text('Cálculo'), findsOneWidget);
      expect(find.text('Mobile'), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'formulário de avaliação suporta texto ampliado e tela estreita',
    (tester) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const GestaoAcademicaApp(),
        ),
      );
      await settle(tester);
      final context = tester.element(find.text('Olá, Lucas!'));
      showEditor(
        context,
        AvaliacaoForm(
          disciplinas: [
            Disciplina(
              id: 1,
              periodoId: 1,
              nome: 'Desenvolvimento de Aplicativos para Dispositivos Móveis',
            ),
          ],
        ),
      );
      await settle(tester);
      expect(tester.takeException(), isNull);
      await tapText(tester, 'Cancelar');
    },
  );
}
