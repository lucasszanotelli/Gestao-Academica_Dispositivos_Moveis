import 'dart:async';

import 'package:google_sign_in/google_sign_in.dart';
import 'package:gestao_academica/features/auth/data/auth_controller.dart';
import 'package:gestao_academica/features/auth/data/firebase_auth_service.dart';

class AuthenticatedController extends AuthController {
  @override
  SessaoGoogle build() => const SessaoGoogle(usuario: FakeAuthService.user);
}

class FakeAuthService extends FirebaseAuthService {
  static const user = UsuarioGoogle(
    uid: 'firebase-123',
    id: 'google-123',
    displayName: 'Aluno',
    email: 'aluno@example.com',
  );
  UsuarioGoogle? current;
  UsuarioGoogle? saved;
  String? enteredEmail;
  String? enteredPassword;
  Object? loginError;
  int registrations = 0;
  bool canceled = false;
  Completer<void>? profileReadGate;
  Completer<void>? profileWriteGate;
  bool failProfile = false;
  int calls = 0;
  int saves = 0;
  @override
  Future<void> initialize() async {}
  @override
  UsuarioGoogle? get usuarioAtual => current;
  @override
  Stream<UsuarioGoogle?> get sessoes => const Stream.empty();
  @override
  Future<UsuarioGoogle> entrar() async {
    calls++;
    if (loginError != null) throw loginError!;
    if (canceled) {
      throw const GoogleSignInException(
        code: GoogleSignInExceptionCode.canceled,
      );
    }
    return current = user;
  }

  @override
  Future<UsuarioGoogle> entrarComEmail(String email, String senha) async {
    calls++;
    enteredEmail = email;
    enteredPassword = senha;
    if (loginError != null) throw loginError!;
    return current = user;
  }

  @override
  Future<UsuarioGoogle> cadastrar(String email, String senha) async {
    registrations++;
    enteredEmail = email;
    enteredPassword = senha;
    if (loginError != null) throw loginError!;
    return current = user;
  }

  @override
  Future<UsuarioGoogle> carregarPerfil(UsuarioGoogle user) async {
    await profileReadGate?.future;
    return saved ?? user;
  }

  @override
  Future<void> salvarPerfil(UsuarioGoogle user) async {
    saves++;
    await profileWriteGate?.future;
    saved = user;
    if (failProfile) throw StateError('offline');
  }

  @override
  Future<void> sair() async {
    current = null;
  }
}
