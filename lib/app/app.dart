import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../features/configuracoes/domain/configuracao.dart';
import 'providers.dart';
import 'router/app_router.dart';
import 'theme/app_theme.dart';

class GestaoAcademicaApp extends ConsumerStatefulWidget {
  const GestaoAcademicaApp({super.key});

  @override
  ConsumerState<GestaoAcademicaApp> createState() => _GestaoAcademicaAppState();
}

class _GestaoAcademicaAppState extends ConsumerState<GestaoAcademicaApp> {
  final _router = createRouter();

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(configuracaoProvider).asData?.value;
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
