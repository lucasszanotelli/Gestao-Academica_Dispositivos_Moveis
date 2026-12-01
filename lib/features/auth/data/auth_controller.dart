import 'dart:async';
import 'dart:convert';
import 'dart:developer' as developer;

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_sign_in/google_sign_in.dart';

import 'firebase_auth_service.dart';

class SessaoGoogle {
  const SessaoGoogle({this.usuario, this.ocupado = false, this.erro});
  final UsuarioGoogle? usuario;
  final bool ocupado;
  final String? erro;
}

String? bancoDaConta(String? id) => id == null
    ? null
    : 'conta_${base64Url.encode(utf8.encode(id)).replaceAll('=', '')}.db';

final firebaseAuthServiceProvider = Provider((ref) => FirebaseAuthService());
final authProvider = NotifierProvider<AuthController, SessaoGoogle>(
  AuthController.new,
);

class AuthController extends Notifier<SessaoGoogle> {
  StreamSubscription<UsuarioGoogle?>? _subscription;
  FirebaseAuthService get _service => ref.read(firebaseAuthServiceProvider);

  @override
  SessaoGoogle build() {
    ref.onDispose(() => unawaited(_subscription?.cancel()));
    return const SessaoGoogle();
  }

  Future<void> _initialize() async {
    await _service.initialize();
    _subscription ??= _service.sessoes.listen(
      (user) {
        if (state.ocupado) return;
        if (user != null && user.uid == state.usuario?.uid) return;
        state = SessaoGoogle(
          usuario: user,
          ocupado: state.ocupado,
          erro: state.erro,
        );
      },
      onError: (Object error) {
        state = SessaoGoogle(usuario: state.usuario, erro: _mensagem(error));
      },
    );
  }

  Future<void> restaurar() async {
    try {
      await _initialize();
      // Firebase restaura a sessão persistida sem exigir conexão com o Google.
      final user = _service.usuarioAtual;
      state = SessaoGoogle(usuario: user);
      if (user != null) {
        try {
          state = SessaoGoogle(usuario: await _service.carregarPerfil(user));
        } catch (_) {
          // A sessão local continua válida mesmo sem acesso ao Firestore.
        }
      }
    } catch (error) {
      state = SessaoGoogle(erro: _mensagem(error));
    }
  }

  void limparErro() =>
      state = SessaoGoogle(usuario: state.usuario, ocupado: state.ocupado);

  Future<void> entrar() => _autenticar(() => _service.entrar(), google: true);

  Future<void> entrarComEmail(String email, String senha) =>
      _autenticar(() => _service.entrarComEmail(email, senha));

  Future<void> cadastrar({
    required String nome,
    required String email,
    required String senha,
    required DateTime nascimento,
  }) => _autenticar(() async {
    final user = await _service.cadastrar(email, senha);
    return user.comDados(nome: nome.trim(), nascimento: nascimento);
  }, novoCadastro: true);

  Future<void> _autenticar(
    Future<UsuarioGoogle> Function() action, {
    bool novoCadastro = false,
    bool google = false,
  }) async {
    if (state.ocupado) return;
    state = SessaoGoogle(usuario: state.usuario, ocupado: true);
    try {
      await _initialize();
      var user = await action();
      // O acesso ao painel depende do Firebase Auth; perfil remoto é complementar.
      state = SessaoGoogle(usuario: user, ocupado: true);
      if (!novoCadastro) {
        try {
          user = await _service.carregarPerfil(user);
        } catch (_) {
          // Uma falha de perfil não impede autenticação.
        }
      }
      await _salvarPerfil(user);
    } catch (error) {
      final code = switch (error) {
        GoogleSignInException() => error.code.name,
        FirebaseAuthException() => error.code,
        _ => error.runtimeType.toString(),
      };
      // Registra somente método e código, sem tokens, senha ou dados pessoais.
      developer.log(
        'Falha de autenticação: metodo=${google ? 'google' : 'email'}, codigo=$code',
        name: 'gestao_academica.auth',
      );
      state = SessaoGoogle(
        usuario: state.usuario,
        erro: _mensagem(error, google: google),
      );
    }
  }

  Future<void> salvarPerfil() async {
    final user = state.usuario;
    if (state.ocupado || user == null) return;
    state = SessaoGoogle(usuario: user, ocupado: true);
    await _salvarPerfil(user);
  }

  Future<void> _salvarPerfil(UsuarioGoogle user) async {
    try {
      await _service.salvarPerfil(user);
      state = SessaoGoogle(usuario: user);
    } catch (_) {
      state = SessaoGoogle(
        usuario: user,
        erro: 'Você entrou, mas não foi possível salvar seu perfil no Firebase. Tente salvar novamente.',
      );
    }
  }

  Future<void> sair() async {
    if (state.ocupado) return;
    state = SessaoGoogle(usuario: state.usuario, ocupado: true);
    try {
      await _service.sair();
      state = const SessaoGoogle();
    } catch (error) {
      state = SessaoGoogle(
        usuario: _service.usuarioAtual,
        erro: _mensagem(error),
      );
    }
  }

  String? _mensagem(Object error, {bool google = false}) {
    if (error is GoogleSignInException) {
      if (error.code == GoogleSignInExceptionCode.canceled) {
        return 'O login com Google não foi concluído. Se você selecionou uma conta, tente novamente. Se continuar, a configuração do aplicativo precisa ser verificada.';
      }
      if (error.code == GoogleSignInExceptionCode.clientConfigurationError) {
        return 'O login com Google está indisponível por um problema na configuração do aplicativo.';
      }
    }
    if (error is FirebaseAuthException) {
      if ([
        'popup-closed-by-user',
        'cancelled-popup-request',
      ].contains(error.code)) {
        return null;
      }
      switch (error.code) {
        case 'invalid-email':
          return 'Informe um e-mail válido.';
        case 'invalid-credential':
          return google
              ? 'Não foi possível validar a conta Google. Tente novamente.'
              : 'E-mail ou senha incorretos.';
        case 'wrong-password':
        case 'user-not-found':
          return 'E-mail ou senha incorretos.';
        case 'email-already-in-use':
          return 'Este e-mail já possui uma conta. Entre com seu método de login.';
        case 'weak-password':
          return 'A senha não atende aos requisitos de segurança do Firebase.';
        case 'too-many-requests':
          return 'Muitas tentativas. Aguarde um pouco e tente novamente.';
        case 'user-disabled':
          return 'Esta conta foi desativada.';
        case 'account-exists-with-different-credential':
          return 'Use o método de login já associado a este e-mail.';
      }
      if (error.code == 'network-request-failed') {
        return 'Confira sua conexão e tente entrar novamente.';
      }
      if (error.code == 'operation-not-allowed') {
        return 'Ative este método de login no Firebase Authentication.';
      }
    }
    if (error is StateError) {
      return 'Configure o projeto Firebase com flutterfire configure para ativar o login.';
    }
    if (error is UnsupportedError) {
      return 'Login disponível em Android, iOS e macOS.';
    }
    return 'Não foi possível conectar ao Firebase. Confira a conexão e a configuração do login e tente novamente.';
  }
}
