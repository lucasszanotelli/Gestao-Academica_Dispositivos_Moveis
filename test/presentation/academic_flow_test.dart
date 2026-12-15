import 'package:flutter/material.dart';
import 'package:gestao_academica/features/auth/data/auth_controller.dart';

import '../support/auth_fakes.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gestao_academica/app/app.dart';
import 'package:gestao_academica/app/providers.dart';

import '../widget_test.dart' show TestSettingsController;
import 'memory_repositories.dart';

import 'package:gestao_academica/features/periodos/domain/periodo_letivo.dart';
import 'package:gestao_academica/features/disciplinas/domain/disciplina.dart';
import 'package:gestao_academica/features/atividades/domain/atividade.dart';
import 'package:gestao_academica/features/avaliacoes/domain/avaliacao.dart';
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
        authProvider.overrideWith(AuthenticatedController.new),
        configuracaoProvider.overrideWith(TestSettingsController.new),
        periodoRepositoryProvider.overrideWithValue(MemoryPeriodos()),
        disciplinaRepositoryProvider.overrideWithValue(MemoryDisciplinas()),
        atividadeRepositoryProvider.overrideWithValue(MemoryAtividades()),
        avaliacaoRepositoryProvider.overrideWithValue(MemoryAvaliacoes()),
      ],
    );
  });
  tearDown(() => container.dispose());

  testWidgets('nova atividade mostra disciplinas do período selecionado', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final periodos = container.read(periodoRepositoryProvider);
    final disciplinas = container.read(disciplinaRepositoryProvider);
    final atual = await periodos.salvar(
      PeriodoLetivo(
        nome: 'Atual',
        dataInicio: DateTime(2026),
        dataFim: DateTime(2026, 6),
        ativo: true,
      ),
    );
    final anterior = await periodos.salvar(
      PeriodoLetivo(
        nome: 'Anterior',
        dataInicio: DateTime(2025),
        dataFim: DateTime(2025, 6),
      ),
    );
    final mobile = await disciplinas.salvar(
      Disciplina(periodoId: atual, nome: 'Mobile'),
    );
    final calculo = await disciplinas.salvar(
      Disciplina(periodoId: anterior, nome: 'Cálculo'),
    );

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const GestaoAcademicaApp(),
      ),
    );
    await settle(tester);
    await tapText(tester, 'Nova atividade');
    final campos = find.byType(DropdownButtonFormField<int>);
    expect(find.text('Atual (ativo)'), findsOneWidget);
    expect(find.text('Mobile'), findsOneWidget);
    await tester.ensureVisible(campos.last);
    await tester.tap(campos.last);
    await settle(tester);
    expect(find.text('Cálculo'), findsNothing);
    await tester.tapAt(const Offset(5, 5));
    await settle(tester);

    await enter(tester, 'Título da atividade', 'Revisar integrais');
    await tester.ensureVisible(campos.first);
    await tester.tap(campos.first);
    await settle(tester);
    await tapText(tester, 'Anterior');
    expect(find.text('Cálculo'), findsOneWidget);
    expect(find.text('Mobile'), findsNothing);
    await tapText(tester, 'Salvar');

    final atividades = container.read(atividadeRepositoryProvider);
    expect(
      (await atividades.listar(calculo)).single.titulo,
      'Revisar integrais',
    );
    expect(await atividades.listar(mobile), isEmpty);
    expect((await periodos.ativo())?.id, atual);

    await tapText(tester, 'Nova atividade');
    expect(find.text('Atual (ativo)'), findsOneWidget);
    expect(find.text('Mobile'), findsOneWidget);
    await tapText(tester, 'Cancelar');
  });

  testWidgets('calendário mostra eventos coloridos e abre os detalhes do dia', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final hoje = DateTime.now();
    final dia = DateTime(hoje.year, hoje.month + 1, 15);
    final periodo = await container
        .read(periodoRepositoryProvider)
        .salvar(
          PeriodoLetivo(
            nome: 'Período arquivado',
            dataInicio: dia,
            dataFim: dia,
          ),
        );
    final disciplinas = container.read(disciplinaRepositoryProvider);
    const roxo = Color(0xFF3949AB);
    const verde = Color(0xFF2E7D32);
    final mobile = await disciplinas.salvar(
      Disciplina(periodoId: periodo, nome: 'Mobile', cor: roxo.toARGB32()),
    );
    final redes = await disciplinas.salvar(
      Disciplina(periodoId: periodo, nome: 'Redes', cor: verde.toARGB32()),
    );
    final avaliacoes = container.read(avaliacaoRepositoryProvider);
    final prova = await avaliacoes.salvar(
      Avaliacao(
        disciplinaId: mobile,
        titulo: 'Prova de Flutter',
        dataAvaliacao: DateTime(dia.year, dia.month, dia.day, 9).toUtc(),
        peso: 2,
      ),
    );
    await container
        .read(atividadeRepositoryProvider)
        .salvar(
          Atividade(
            disciplinaId: redes,
            titulo: 'Projeto de redes',
            descricao: 'Entregar o diagrama e a documentação.',
            dataEntrega: DateTime(dia.year, dia.month, dia.day, 14),
          ),
        );
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const GestaoAcademicaApp(),
      ),
    );
    await settle(tester);
    await tapText(tester, 'Agenda');
    await tester.tap(find.byTooltip('Próximo mês'));
    await settle(tester);

    final marcaRoxa = find.byKey(ValueKey((dia, roxo)));
    final marcaVerde = find.byKey(ValueKey((dia, verde)));
    expect(marcaRoxa, findsOneWidget);
    expect(marcaVerde, findsOneWidget);
    await tapText(tester, '15');
    expect(
      tester.getTopLeft(find.text('Prova de Flutter')).dy,
      lessThan(tester.getTopLeft(find.text('Projeto de redes')).dy),
    );
    await tapText(tester, 'Prova de Flutter');
    expect(find.text('Peso: 2.0\nNota pendente'), findsOneWidget);
    await tapText(tester, 'Fechar');
    await tapText(tester, 'Projeto de redes');
    expect(find.text('Entregar o diagrama e a documentação.'), findsOneWidget);
    await tapText(tester, 'Fechar');

    final filtro = find.byType(DropdownButton<int>);
    await tester.tap(filtro);
    await settle(tester);
    await tapText(tester, 'Redes');
    expect(marcaRoxa, findsNothing);
    expect(marcaVerde, findsOneWidget);
    expect(find.text('Prova de Flutter'), findsNothing);
    await tester.tap(filtro);
    await settle(tester);
    await tapText(tester, 'Todas as disciplinas');
    expect(marcaRoxa, findsOneWidget);

    await avaliacoes.excluir(prova);
    container.invalidate(avaliacoesDisciplinaProvider(mobile));
    await tester.pump();
    await settle(tester);
    expect(marcaRoxa, findsNothing);
    expect(find.text('Prova de Flutter'), findsNothing);
  });

  testWidgets('agenda cadastra disciplina e compromissos no dia selecionado', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final hoje = DateTime.now();
    final dia = DateTime(hoje.year, hoje.month, 15);
    final periodo = await container
        .read(periodoRepositoryProvider)
        .salvar(
          PeriodoLetivo(
            nome: 'Período atual',
            dataInicio: DateTime(dia.year, dia.month),
            dataFim: DateTime(dia.year, dia.month + 1, 0),
            ativo: true,
          ),
        );
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const GestaoAcademicaApp(),
      ),
    );
    await settle(tester);
    await tapText(tester, 'Agenda');
    await tapText(tester, '15');
    await tapText(tester, 'Adicionar');
    await tapText(tester, 'Nova disciplina');
    await enter(tester, 'Nome da disciplina', 'Design Mobile');
    await tapText(tester, 'Salvar');
    final disciplinas = await container
        .read(disciplinaRepositoryProvider)
        .listar(periodo);
    expect(disciplinas.single.nome, 'Design Mobile');
    final id = disciplinas.single.id!;

    await tapText(tester, 'Adicionar');
    await tapText(tester, 'Nova atividade');
    await enter(tester, 'Título da atividade', 'Preparar protótipo');
    await tapText(tester, 'Salvar');
    final atividades = await container
        .read(atividadeRepositoryProvider)
        .listar(id);
    expect(atividades.single.dataEntrega, dia);
    expect(find.text('Preparar protótipo'), findsOneWidget);

    await tapText(tester, 'Adicionar');
    await tapText(tester, 'Nova avaliação');
    await enter(tester, 'Nome da avaliação', 'Apresentação do protótipo');
    await tapText(tester, 'Salvar');
    final avaliacoes = await container
        .read(avaliacaoRepositoryProvider)
        .listar(id);
    expect(avaliacoes.single.dataAvaliacao, dia);
    expect(find.text('Apresentação do protótipo'), findsOneWidget);

    await tapText(tester, 'Lista');
    expect(find.text('Atividades acadêmicas'), findsOneWidget);
    expect(find.text('Preparar protótipo'), findsOneWidget);
    await tapText(tester, 'Calendário');
    expect(find.text('Apresentação do protótipo'), findsOneWidget);
  });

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
    await tapText(tester, 'Agenda');
    await tapText(tester, 'Lista');
    await tapText(tester, 'Nova atividade');
    await enter(tester, 'Título da atividade', 'Projeto Flutter');
    await enter(tester, 'Descrição (opcional)', 'Entrega final');
    await tapText(tester, 'Salvar');
    expect(find.text('Projeto Flutter'), findsOneWidget);
    await tapText(tester, 'Projeto Flutter');
    await enter(tester, 'Descrição (opcional)', 'Descrição revisada');
    await tapText(tester, 'Salvar');
    expect(find.textContaining('Descrição revisada'), findsOneWidget);

    await tapText(tester, 'Disciplinas');
    await tapText(tester, 'Mobile');
    for (final titulo in ['Prova 2', 'Projeto Flutter']) {
      final card = find.widgetWithText(Card, titulo);
      await tester.ensureVisible(card);
      expect(
        find.descendant(of: card, matching: find.byType(RecordActions)),
        findsNothing,
      );
    }
    final checkbox = find.byType(Checkbox);
    final periodo = (await container.read(periodoRepositoryProvider).ativo())!;
    final disciplina =
        (await container.read(disciplinaRepositoryProvider).listar(periodo.id!))
            .single;
    final atividades = container.read(atividadeRepositoryProvider);

    await tester.ensureVisible(checkbox);
    await settle(tester);
    expect(tester.widget<Checkbox>(checkbox).value, isFalse);
    await tester.tap(checkbox);
    await settle(tester);
    expect(tester.widget<Checkbox>(checkbox).value, isTrue);
    expect(
      (await atividades.listar(disciplina.id!)).single.dataConclusao,
      isNotNull,
    );
    await tester.ensureVisible(checkbox);
    await settle(tester);
    await tester.tap(checkbox);
    await settle(tester);
    expect(tester.widget<Checkbox>(checkbox).value, isFalse);
    expect(
      (await atividades.listar(disciplina.id!)).single.dataConclusao,
      isNull,
    );

    await tester.tap(find.byTooltip('Voltar'));
    await settle(tester);
    await tapText(tester, 'Agenda');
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
  testWidgets('seletor consulta disciplinas sem alterar o período ativo', (
    tester,
  ) async {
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

    final seletor = find.byType(DropdownButton<int>);
    await tester.tap(seletor);
    await settle(tester);
    await tapText(tester, 'Anterior');
    expect(find.text('Cálculo'), findsOneWidget);
    expect(find.text('Mobile'), findsNothing);
    expect((await periods.ativo())?.id, second);
    await tapText(tester, 'Nova disciplina');
    await enter(tester, 'Nome da disciplina', 'Álgebra');
    await tapText(tester, 'Salvar');
    expect(find.text('Álgebra'), findsOneWidget);
    expect(
      (await courses.listar(first)).map((d) => d.nome),
      contains('Álgebra'),
    );
    expect((await courses.listar(second)).map((d) => d.nome), ['Mobile']);

    await tester.tap(seletor);
    await settle(tester);
    await tapText(tester, 'Atual (ativo)');
    expect(find.text('Mobile'), findsOneWidget);
    expect(find.text('Álgebra'), findsNothing);

    await tester.tap(find.byTooltip('Mais opções'));
    await settle(tester);
    await tapText(tester, 'Períodos letivos');
    await tester.tap(find.text('Consultar disciplinas').first);
    await settle(tester);
    expect(find.text('Cálculo'), findsOneWidget);
    expect(find.text('Mobile'), findsNothing);
    expect(tester.takeException(), isNull);
  });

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
