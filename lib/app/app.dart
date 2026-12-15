import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../features/auth/data/auth_controller.dart';

import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../features/configuracoes/domain/configuracao.dart';
import '../features/lembretes/data/lembretes_locais.dart';
import 'providers.dart';
import 'router/app_router.dart';
import 'theme/app_theme.dart';

class GestaoAcademicaApp extends ConsumerStatefulWidget {
  const GestaoAcademicaApp({super.key});

  @override
  ConsumerState<GestaoAcademicaApp> createState() => _GestaoAcademicaAppState();
}

class _GestaoAcademicaAppState extends ConsumerState<GestaoAcademicaApp> {
  final _authRefresh = ValueNotifier<int>(0);
  late final GoRouter _router;
  late final LembretesLocais _lembretes;
  AppLifecycleListener? _cicloDeVida;

  @override
  void initState() {
    super.initState();
    _router = createRouter(
      autenticado: () => ref.read(authProvider).usuario != null,
      refreshListenable: _authRefresh,
    );
    _lembretes = ref.read(lembretesLocaisProvider);
    ref.listenManual(authProvider.select((session) => session.usuario?.uid), (
      _,
      next,
    ) {
      _authRefresh.value++;
      if (_lembretes.disponivel) {
        unawaited(_verificarLembretes(_lembretes.sincronizar(null, [])));
      }
    });
    if (_lembretes.disponivel) {
      _lembretes.aoAbrir = _abrirLembrete;
      unawaited(_verificarLembretes(_abrirLembreteInicial()));
      ref.listenManual(planoLembretesProvider, (_, next) {
        final plano = next.asData?.value;
        if (plano != null) {
          unawaited(
            _verificarLembretes(
              _lembretes.sincronizar(plano.conta, plano.lembretes),
            ),
          );
        }
      }, fireImmediately: true);
      _cicloDeVida = AppLifecycleListener(
        onResume: () => ref.invalidate(planoLembretesProvider),
      );
    }
  }

  Future<void> _verificarLembretes(Future<void> operacao) async {
    try {
      await operacao;
    } on MissingPluginException {
      // O agendador de plataforma não está disponível nos testes de widgets.
    } catch (error) {
      debugPrint('Falha nos lembretes locais: $error');
    }
  }

  Future<void> _abrirLembreteInicial() async {
    final payload = await _lembretes.aberturaInicial();
    if (payload != null && mounted) _abrirLembrete(payload);
  }

  void _abrirLembrete(String payload) {
    try {
      final dados = jsonDecode(payload);
      final conta = ref.read(authProvider).usuario?.uid;
      if (dados is! Map || conta == null || dados['conta'] != conta) return;
      final compromisso = dados['compromisso'];
      if (compromisso is int) _router.go('/agenda?instante=$compromisso');
    } on FormatException {
      // Ignora notificações com conteúdo inválido.
    }
  }

  @override
  void dispose() {
    _cicloDeVida?.dispose();
    _lembretes.aoAbrir = null;
    _router.dispose();
    _authRefresh.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authProvider).usuario;
    final settings = user == null
        ? null
        : ref.watch(configuracaoProvider).asData?.value;
    return MaterialApp.router(
      title: 'Gestão Acadêmica',
      debugShowCheckedModeBanner: false,
      locale: const Locale('pt', 'BR'),
      supportedLocales: const [Locale('pt', 'BR')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      theme: AppTheme.forBrightness(Brightness.light),
      darkTheme: AppTheme.forBrightness(Brightness.dark),
      themeMode: switch (settings?.tema) {
        TemaApp.claro => ThemeMode.light,
        TemaApp.escuro => ThemeMode.dark,
        _ => ThemeMode.system,
      },
      routerConfig: _router,
    );
  }
}
