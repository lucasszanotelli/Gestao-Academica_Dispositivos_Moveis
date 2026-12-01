import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gestao_academica/app/providers.dart';
import 'package:gestao_academica/features/auth/data/auth_controller.dart';

import '../support/auth_fakes.dart';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;

  late FakeAuthService service;
  late ProviderContainer container;
  setUp(() {
    service = FakeAuthService();
    container = ProviderContainer(
      overrides: [firebaseAuthServiceProvider.overrideWithValue(service)],
    );
  });
  tearDown(() => container.dispose());

  test('restaura sessão Firebase e mantém o banco pelo ID Google', () async {
    service.current = FakeAuthService.user;
    await container.read(authProvider.notifier).restaurar();
    expect(container.read(authProvider).usuario?.uid, 'firebase-123');
    expect(
      container.read(databaseProvider).databaseName,
      bancoDaConta('google-123'),
    );
    expect(service.calls, 0);
    await container.read(authProvider.notifier).sair();
    expect(container.read(authProvider).usuario, isNull);
    expect(container.read(databaseProvider).databaseName, isNull);
  });

  test(
    'cancelamento mostra feedback e cliques repetidos não duplicam login',
    () async {
      final controller = container.read(authProvider.notifier);
      service.canceled = true;
      await controller.entrar();
      expect(container.read(authProvider).usuario, isNull);
      expect(
        container.read(authProvider).erro,
        contains('login com Google não foi concluído'),
      );
      service.canceled = false;
      await Future.wait([controller.entrar(), controller.entrar()]);
      expect(service.calls, 2);
      expect(service.saves, 1);
      expect(container.read(authProvider).ocupado, isFalse);
    },
  );

  test(
    'falha ao salvar perfil preserva login e permite nova tentativa',
    () async {
      final controller = container.read(authProvider.notifier);
      service.failProfile = true;
      await controller.entrar();
      expect(container.read(authProvider).usuario?.uid, 'firebase-123');
      expect(container.read(authProvider).erro, contains('salvar seu perfil'));
      service.failProfile = false;
      await controller.salvarPerfil();
      expect(service.calls, 1);
      expect(service.saves, 2);
      expect(container.read(authProvider).erro, isNull);
    },
  );
  test(
    'login com e-mail preserva senha e trata credenciais inválidas',
    () async {
      service.loginError = FirebaseAuthException(code: 'invalid-credential');
      final controller = container.read(authProvider.notifier);
      await controller.entrarComEmail('aluno@example.com', ' senha ');
      expect(container.read(authProvider).erro, 'E-mail ou senha incorretos.');
      expect(container.read(authProvider).usuario, isNull);
      service.loginError = null;
      await controller.entrarComEmail('aluno@example.com', ' senha ');
      expect(service.enteredPassword, ' senha ');
      expect(container.read(authProvider).usuario?.uid, 'firebase-123');
    },
  );

  test('cadastro salva nome e nascimento sem gravar senha no perfil', () async {
    final controller = container.read(authProvider.notifier);
    await controller.cadastrar(
      nome: ' Marina ',
      email: 'marina@example.com',
      senha: 'segredo123',
      nascimento: DateTime(2000, 2, 29),
    );
    expect(service.registrations, 1);
    expect(service.saved?.displayName, 'Marina');
    expect(service.saved?.dataNascimento, DateTime(2000, 2, 29));
    expect(
      container.read(authProvider).usuario?.dataNascimento,
      DateTime(2000, 2, 29),
    );
  });
  test(
    'credencial Google inválida não é apresentada como erro de senha',
    () async {
      service.loginError = FirebaseAuthException(code: 'invalid-credential');
      await container.read(authProvider.notifier).entrar();
      expect(
        container.read(authProvider).erro,
        contains('validar a conta Google'),
      );
      expect(container.read(authProvider).usuario, isNull);
    },
  );
}
