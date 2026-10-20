import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../features/atividades/presentation/atividades_page.dart';
import '../../features/calendario/presentation/calendario_page.dart';
import '../../features/configuracoes/presentation/configuracoes_page.dart';
import '../../features/dashboard/presentation/dashboard_page.dart';
import '../../features/disciplinas/presentation/disciplinas_page.dart';
import '../../features/periodos/presentation/periodos_page.dart';
import 'app_shell.dart';
import '../../features/disciplinas/presentation/disciplina_detail_page.dart';
import '../../features/avaliacoes/presentation/avaliacoes_page.dart';

GoRouter createRouter() => GoRouter(
  initialLocation: '/',
  routes: [
    StatefulShellRoute.indexedStack(
      builder: (context, state, shell) => AppShell(shell: shell),
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/',
              builder: (context, state) => const DashboardPage(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/disciplinas',
              builder: (context, state) => const DisciplinasPage(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/atividades',
              builder: (context, state) => const AtividadesPage(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/calendario',
              builder: (context, state) => const CalendarioPage(),
            ),
          ],
        ),
      ],
    ),
    GoRoute(
      path: '/disciplinas/:id',
      builder: (context, state) => DisciplinaDetailPage(
        id: int.tryParse(state.pathParameters['id'] ?? '') ?? -1,
      ),
    ),
    GoRoute(
      path: '/disciplinas/:id/avaliacoes',
      builder: (context, state) => AvaliacoesPage(
        disciplinaId: int.tryParse(state.pathParameters['id'] ?? '') ?? -1,
      ),
    ),
    GoRoute(
      path: '/periodos/:id/disciplinas',
      builder: (context, state) => DisciplinasPage(
        periodoId: int.tryParse(state.pathParameters['id'] ?? '') ?? -1,
      ),
    ),
    GoRoute(
      path: '/periodos',
      builder: (context, state) => const PeriodosPage(),
    ),
    GoRoute(
      path: '/configuracoes',
      builder: (context, state) => const ConfiguracoesPage(),
    ),
  ],
  errorBuilder: (context, state) => Scaffold(
    appBar: AppBar(title: const Text('Página não encontrada')),
    body: Center(
      child: FilledButton(
        onPressed: () => context.go('/'),
        child: const Text('Voltar ao início'),
      ),
    ),
  ),
);
