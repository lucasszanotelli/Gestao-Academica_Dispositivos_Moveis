import 'package:flutter/material.dart';
import 'package:gestao_academica/features/auth/data/auth_controller.dart';

import 'support/auth_fakes.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:gestao_academica/app/app.dart';
import 'package:gestao_academica/app/providers.dart';
import 'package:gestao_academica/core/errors/app_exception.dart';
import 'package:gestao_academica/features/configuracoes/domain/configuracao.dart';

class TestSettingsController extends ConfiguracaoController {
  @override
  Future<Configuracao> build() async => Configuracao(nomeUsuario: 'Lucas');

  @override
  Future<void> salvar(Configuracao value) async => state = AsyncData(value);
}

Future<void> mountApp(WidgetTester tester) async {
  await tester.pumpWidget(
    ProviderScope(
      retry: (retryCount, error) => null,
      overrides: [
        authProvider.overrideWith(AuthenticatedController.new),
        configuracaoProvider.overrideWith(TestSettingsController.new),
        periodoAtivoProvider.overrideWith((ref) async => null),
        periodosProvider.overrideWith((ref) async => []),
      ],
      child: const GestaoAcademicaApp(),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('navega pelas quatro abas e abre períodos com retorno', (
    tester,
  ) async {
    await mountApp(tester);
    expect(find.text('Olá, Lucas!'), findsOneWidget);
    expect(find.text('Nenhum período ativo'), findsOneWidget);
    for (final item in {
      'Disciplinas': 'Suas disciplinas',
      'Agenda': 'Calendário acadêmico',
      'Perfil': 'Meu perfil',
    }.entries) {
      await tester.tap(find.text(item.key));
      await tester.pumpAndSettle();
      expect(find.text(item.value), findsOneWidget);
    }
    await tester.tap(find.text('Início'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Períodos letivos'));
    await tester.pumpAndSettle();
    expect(find.text('Nenhum período cadastrado'), findsOneWidget);
    await tester.tap(find.byTooltip('Voltar'));
    await tester.pumpAndSettle();
    expect(find.text('Olá, Lucas!'), findsOneWidget);
  });

  testWidgets('nome e tema atualizam após salvar e menu preserva retorno', (
    tester,
  ) async {
    await mountApp(tester);
    await tester.tap(find.byTooltip('Mais opções'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Configurações'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Marina');
    await tester.tap(find.byType(DropdownButtonFormField<TemaApp>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Escuro').last);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Salvar preferências'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Salvar preferências'));
    await tester.pumpAndSettle();
    expect(find.text('Preferências salvas.'), findsOneWidget);
    expect(
      tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode,
      ThemeMode.dark,
    );
    await tester.tap(find.byTooltip('Voltar'));
    await tester.pumpAndSettle();
    expect(find.text('Olá, Marina!'), findsOneWidget);
  });

  testWidgets('endereços antigos abrem a visão correspondente da agenda', (
    tester,
  ) async {
    await mountApp(tester);
    final router = GoRouter.of(tester.element(find.text('Gestão Acadêmica')));
    router.go('/atividades');
    await tester.pumpAndSettle();
    expect(find.text('Atividades acadêmicas'), findsOneWidget);
    router.go('/calendario');
    await tester.pumpAndSettle();
    expect(find.text('Calendário acadêmico'), findsOneWidget);
  });

  testWidgets('telas aceitam texto ampliado em smartphone estreito', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await mountApp(tester);
    expect(tester.takeException(), isNull);
    for (final name in ['Disciplinas', 'Agenda', 'Perfil']) {
      await tester.tap(find.text(name));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('perfil seleciona nascimento válido pelo calendário e salva', (
    tester,
  ) async {
    await mountApp(tester);
    await tester.tap(find.text('Perfil'));
    await tester.pumpAndSettle();
    Finder campo(String label) => find.widgetWithText(TextFormField, label);
    await tester.enterText(campo('Nome'), 'Marina');
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();
    await tester.ensureVisible(campo('Data de nascimento'));
    await tester.pumpAndSettle();
    await tester.tap(campo('Data de nascimento'));
    await tester.pumpAndSettle();
    final picker = tester.widget<DatePickerDialog>(
      find.byType(DatePickerDialog),
    );
    final hoje = DateUtils.dateOnly(DateTime.now());
    expect(picker.firstDate, DateTime(1900));
    expect(picker.lastDate, hoje);
    expect(picker.initialEntryMode, DatePickerEntryMode.calendarOnly);
    await tester.tap(find.text('1').last);
    await tester.tap(find.text('Selecionar'));
    await tester.pumpAndSettle();
    // Cancelar a reabertura mantém a data selecionada.
    await tester.tap(find.byTooltip('Selecionar data de nascimento'));
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<DatePickerDialog>(find.byType(DatePickerDialog))
          .initialDate,
      DateTime(hoje.year, hoje.month, 1),
    );
    await tester.tap(find.text('Cancelar'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(campo('Escola ou faculdade'));
    await tester.enterText(campo('Escola ou faculdade'), 'IFES');
    final salvar = find.widgetWithText(FilledButton, 'Salvar perfil');
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();
    await tester.ensureVisible(salvar);
    await tester.pumpAndSettle();
    await tester.tap(salvar);
    await tester.pumpAndSettle();
    final settings = ProviderScope.containerOf(
      tester.element(find.byType(MaterialApp)),
    ).read(configuracaoProvider).requireValue;
    expect(settings.nomeUsuario, 'Marina');
    expect(settings.dataNascimento, DateTime(hoje.year, hoje.month, 1));
    expect(settings.instituicao, 'IFES');
  });

  testWidgets('erro de persistência oferece nova tentativa', (tester) async {
    var attempts = 0;
    await tester.pumpWidget(
      ProviderScope(
        retry: (retryCount, error) => null,
        overrides: [
          authProvider.overrideWith(AuthenticatedController.new),
          configuracaoProvider.overrideWith(TestSettingsController.new),
          periodoAtivoProvider.overrideWith((ref) async {
            if (attempts++ == 0) {
              throw const PersistenceException('Falha ao ler período.');
            }
            return null;
          }),
        ],
        child: const GestaoAcademicaApp(),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Falha ao ler período.'), findsOneWidget);
    await tester.tap(find.text('Tentar novamente'));
    await tester.pumpAndSettle();
    expect(find.text('Nenhum período ativo'), findsOneWidget);
  });
}
