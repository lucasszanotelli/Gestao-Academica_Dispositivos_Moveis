import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../../../firebase_options.dart';
import '../../../core/utils/validation.dart';

class UsuarioGoogle {
  const UsuarioGoogle({
    required this.uid,
    required this.id,
    this.displayName,
    this.email,
    this.photoURL,
    this.dataNascimento,
  });

  final String uid;
  // Preserva o identificador Google usado pelos bancos locais existentes.
  final String id;
  final String? displayName;
  final String? email;
  final String? photoURL;
  final DateTime? dataNascimento;

  UsuarioGoogle comDados({String? nome, DateTime? nascimento}) => UsuarioGoogle(
    uid: uid,
    id: id,
    displayName: nome ?? displayName,
    email: email,
    photoURL: photoURL,
    dataNascimento: nascimento ?? dataNascimento,
  );

  factory UsuarioGoogle.fromFirebase(User user) {
    final google = user.providerData.where((p) => p.providerId == 'google.com');
    return UsuarioGoogle(
      uid: user.uid,
      id: google.isEmpty ? user.uid : (google.first.uid ?? user.uid),
      displayName: user.displayName,
      email: user.email,
      photoURL: user.photoURL,
    );
  }
}

class FirebaseAuthService {
  Future<void>? _initialization;

  Future<void> initialize() =>
      _initialization ??= _setup().catchError((Object e) {
        _initialization = null;
        throw e;
      });

  Future<void> _setup() async {
    if (!kIsWeb &&
        ![
          TargetPlatform.android,
          TargetPlatform.iOS,
          TargetPlatform.macOS,
        ].contains(defaultTargetPlatform)) {
      throw UnsupportedError('Plataforma sem suporte neste app.');
    }
    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
    }
  }

  Future<void>? _googleInitialization;
  Future<void> _initializeGoogle() =>
      _googleInitialization ??= _setupGoogle().catchError((Object error) {
        _googleInitialization = null;
        throw error;
      });

  Future<void> _setupGoogle() async {
    const serverId = String.fromEnvironment('GOOGLE_SERVER_CLIENT_ID');
    const clientId = String.fromEnvironment('GOOGLE_CLIENT_ID');
    await GoogleSignIn.instance.initialize(
      serverClientId: serverId.isEmpty ? null : serverId,
      clientId: clientId.isEmpty ? null : clientId,
    );
  }

  UsuarioGoogle? get usuarioAtual {
    final user = FirebaseAuth.instance.currentUser;
    return user == null ? null : UsuarioGoogle.fromFirebase(user);
  }

  Stream<UsuarioGoogle?> get sessoes => FirebaseAuth.instance
      .authStateChanges()
      .map((user) => user == null ? null : UsuarioGoogle.fromFirebase(user));

  Future<UsuarioGoogle> entrar() async {
    final UserCredential result;
    if (kIsWeb) {
      result = await FirebaseAuth.instance.signInWithPopup(
        GoogleAuthProvider(),
      );
    } else {
      await _initializeGoogle();
      final account = await GoogleSignIn.instance.authenticate();
      final token = account.authentication.idToken;
      if (token == null) {
        throw FirebaseAuthException(code: 'invalid-credential');
      }
      result = await FirebaseAuth.instance.signInWithCredential(
        GoogleAuthProvider.credential(idToken: token),
      );
    }
    return UsuarioGoogle.fromFirebase(result.user!);
  }

  Future<UsuarioGoogle> entrarComEmail(String email, String senha) async {
    final result = await FirebaseAuth.instance.signInWithEmailAndPassword(
      email: email.trim(),
      password: senha,
    );
    return UsuarioGoogle.fromFirebase(result.user!);
  }

  Future<UsuarioGoogle> cadastrar(String email, String senha) async {
    final result = await FirebaseAuth.instance.createUserWithEmailAndPassword(
      email: email.trim(),
      password: senha,
    );
    return UsuarioGoogle.fromFirebase(result.user!);
  }

  Future<UsuarioGoogle> carregarPerfil(UsuarioGoogle user) async {
    final doc = await FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .get()
        .timeout(const Duration(seconds: 8));
    final data = doc.data();
    return user.comDados(
      nome: data?['displayName'] as String?,
      nascimento: DateTime.tryParse(data?['birthDate'] as String? ?? ''),
    );
  }

  Future<void> salvarPerfil(UsuarioGoogle user) async {
    final current = FirebaseAuth.instance.currentUser;
    if (current == null || current.uid != user.uid) return;
    if (current.displayName != user.displayName) {
      await current.updateDisplayName(user.displayName);
    }
    // Merge preserva campos adicionais. Senhas ficam exclusivamente no Firebase Auth.
    await FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .set({
          'displayName': user.displayName,
          'email': user.email,
          'photoURL': user.photoURL,
          'updatedAt': FieldValue.serverTimestamp(),
          if (user.dataNascimento != null)
            'birthDate': encodeDate(user.dataNascimento!),
        }, SetOptions(merge: true))
        .timeout(const Duration(seconds: 15));
  }

  Future<void> sair() async {
    // Encerra primeiro a sessão que autoriza acesso aos dados do Firebase.
    await FirebaseAuth.instance.signOut();
    if (!kIsWeb && _googleInitialization != null) {
      await GoogleSignIn.instance.signOut();
    }
  }
}
