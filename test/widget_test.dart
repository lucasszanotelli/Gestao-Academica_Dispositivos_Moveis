import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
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
      'Atividades': 'Atividades acadêmicas',
      'Calendário': 'Calendário acadêmico',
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
    for (final name in ['Disciplinas', 'Atividades', 'Calendário']) {
      await tester.tap(find.text(name));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('erro de persistência oferece nova tentativa', (tester) async {
    var attempts = 0;
    await tester.pumpWidget(
      ProviderScope(
        retry: (retryCount, error) => null,
        overrides: [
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
