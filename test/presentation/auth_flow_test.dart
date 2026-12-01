import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:gestao_academica/features/auth/presentation/auth_page.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gestao_academica/app/app.dart';
import 'package:gestao_academica/app/providers.dart';
import 'package:gestao_academica/features/auth/data/auth_controller.dart';

import '../support/auth_fakes.dart';
import '../widget_test.dart' show TestSettingsController;

void main() {
  late FakeAuthService service;
  late ProviderContainer container;
  setUp(() {
    service = FakeAuthService();
    container = ProviderContainer(
      overrides: [
        firebaseAuthServiceProvider.overrideWithValue(service),
        configuracaoProvider.overrideWith(TestSettingsController.new),
        periodoAtivoProvider.overrideWith((ref) async => null),
        periodosProvider.overrideWith((ref) async => []),
      ],
    );
  });
  tearDown(() => container.dispose());
  Future<void> mount(WidgetTester tester) async {
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const GestaoAcademicaApp(),
      ),
    );
    await tester.pumpAndSettle();
  }

  Finder field(String label) => find.widgetWithText(TextFormField, label);
  Future<void> fill(WidgetTester tester, String label, String value) async {
    await tester.ensureVisible(field(label));
    await tester.enterText(field(label), value);
  }

  Future<void> tap(WidgetTester tester, String label) async {
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text(label));
    await tester.pumpAndSettle();
    await tester.tap(find.text(label));
    await tester.pumpAndSettle();
  }

  testWidgets(
    'inicia no login, valida campos, mostra erro e entra por e-mail',
    (tester) async {
      await mount(tester);
      expect(find.byType(NavigationBar), findsNothing);
      await tap(tester, 'Entrar');
      expect(find.text('Informe um e-mail válido.'), findsOneWidget);
      expect(find.text('Informe sua senha.'), findsOneWidget);
      expect(service.calls, 0);
      await fill(tester, 'E-mail', 'aluno@example.com');
      await fill(tester, 'Senha', 'senha123');
      service.loginError = FirebaseAuthException(code: 'invalid-credential');
      await tap(tester, 'Entrar');
      expect(find.text('E-mail ou senha incorretos.'), findsOneWidget);
      service.loginError = null;
      await tap(tester, 'Entrar');
      expect(find.byType(NavigationBar), findsOneWidget);
      expect(find.text('Olá, Lucas!'), findsOneWidget);
      await container.read(authProvider.notifier).sair();
      await tester.pumpAndSettle();
      expect(find.text('Entrar com Google'), findsOneWidget);
      expect(find.byType(NavigationBar), findsNothing);
    },
  );

  testWidgets(
    'cadastro valida data e confirmação, salva perfil e abre painel',
    (tester) async {
      await mount(tester);
      await tap(tester, 'Não tenho conta. Cadastrar');
      await fill(tester, 'Nome', 'Marina');
      await fill(tester, 'Data de nascimento', '31/02/2000');
      await fill(tester, 'E-mail', 'marina@example.com');
      await fill(tester, 'Senha', 'senha123');
      await fill(tester, 'Confirmar senha', 'outra');
      await tap(tester, 'Cadastrar');
      expect(find.text('Informe uma data válida: dd/mm/aaaa.'), findsOneWidget);
      expect(find.text('As senhas não coincidem.'), findsOneWidget);
      expect(service.registrations, 0);
      await fill(tester, 'Data de nascimento', '29/02/2000');
      await fill(tester, 'Confirmar senha', 'senha123');
      await tap(tester, 'Cadastrar');
      expect(service.registrations, 1);
      expect(service.saved?.displayName, 'Marina');
      expect(service.saved?.dataNascimento, DateTime(2000, 2, 29));
      expect(find.byType(NavigationBar), findsOneWidget);
    },
  );

  testWidgets('Google abre painel e sessão restaurada pula login', (
    tester,
  ) async {
    await mount(tester);
    await tap(tester, 'Entrar com Google');
    expect(service.calls, 1);
    expect(find.byType(NavigationBar), findsOneWidget);
  });

  testWidgets('Google abre painel antes de carregar ou salvar perfil remoto', (
    tester,
  ) async {
    service.profileReadGate = Completer<void>();
    service.profileWriteGate = Completer<void>();
    await mount(tester);
    await tester.tap(find.text('Entrar com Google'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(service.saves, 0);
    service.profileReadGate!.complete();
    await tester.pump();
    expect(container.read(authProvider).usuario, isNotNull);
    service.profileWriteGate!.complete();
    await tester.pumpAndSettle();
    expect(container.read(authProvider).ocupado, isFalse);
  });

  testWidgets(
    'cancelamento Google informa falha em vez de voltar silenciosamente',
    (tester) async {
      service.canceled = true;
      await mount(tester);
      await tap(tester, 'Entrar com Google');
      expect(
        find.textContaining('login com Google não foi concluído'),
        findsOneWidget,
      );
      expect(find.byType(NavigationBar), findsNothing);
    },
  );

  testWidgets('sessão restaurada abre diretamente a tela principal', (
    tester,
  ) async {
    service.current = FakeAuthService.user;
    await container.read(authProvider.notifier).restaurar();
    await mount(tester);
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('Entrar'), findsNothing);
  });

  testWidgets('rotas internas exigem sessão e login não reabre após entrar', (
    tester,
  ) async {
    await mount(tester);
    final router = GoRouter.of(tester.element(find.byType(AuthPage)));
    router.go('/perfil');
    await tester.pumpAndSettle();
    expect(router.routeInformationProvider.value.uri.path, '/login');
    expect(find.byType(NavigationBar), findsNothing);
    await tap(tester, 'Entrar com Google');
    router.go('/cadastro');
    await tester.pumpAndSettle();
    expect(router.routeInformationProvider.value.uri.path, '/');
    await container.read(authProvider.notifier).sair();
    await tester.pumpAndSettle();
    router.go('/disciplinas/1');
    await tester.pumpAndSettle();
    expect(router.routeInformationProvider.value.uri.path, '/login');
  });

  testWidgets('login e cadastro suportam texto ampliado em tela estreita', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await mount(tester);
    expect(tester.takeException(), isNull);
    await tap(tester, 'Não tenho conta. Cadastrar');
    expect(tester.takeException(), isNull);
    await tester.ensureVisible(field('Confirmar senha'));
    expect(tester.takeException(), isNull);
  });
}
