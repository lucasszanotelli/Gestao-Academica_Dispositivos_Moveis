import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/auth_page.dart';

import '../../features/calendario/presentation/agenda_page.dart';
import '../../features/configuracoes/presentation/configuracoes_page.dart';
import '../../features/dashboard/presentation/dashboard_page.dart';
import '../../features/disciplinas/presentation/disciplinas_page.dart';
import '../../features/periodos/presentation/periodos_page.dart';
import 'app_shell.dart';
import '../../features/perfil/presentation/perfil_page.dart';
import '../../features/disciplinas/presentation/disciplina_detail_page.dart';
import '../../features/avaliacoes/presentation/avaliacoes_page.dart';

GoRouter createRouter({
  required bool Function() autenticado,
  required Listenable refreshListenable,
}) => GoRouter(
  initialLocation: '/',
  refreshListenable: refreshListenable,
  redirect: (context, state) {
    final authRoute =
        state.matchedLocation == '/login' ||
        state.matchedLocation == '/cadastro';
    if (!autenticado()) return authRoute ? null : '/login';
    return authRoute ? '/' : null;
  },
  routes: [
    GoRoute(path: '/login', builder: (context, state) => const AuthPage()),
    GoRoute(
      path: '/cadastro',
      builder: (context, state) => const AuthPage(cadastro: true),
    ),
    GoRoute(
      path: '/atividades',
      redirect: (context, state) => '/agenda?visao=lista',
    ),
    GoRoute(path: '/calendario', redirect: (context, state) => '/agenda'),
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
              path: '/agenda',
              builder: (context, state) {
                final mostrarLista =
                    state.uri.queryParameters['visao'] == 'lista';
                final instante = int.tryParse(
                  state.uri.queryParameters['instante'] ?? '',
                );
                return AgendaPage(
                  key: ValueKey((mostrarLista, instante)),
                  diaInicial: instante == null
                      ? null
                      : DateTime.fromMillisecondsSinceEpoch(instante),
                  mostrarLista: mostrarLista,
                );
              },
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/perfil',
              builder: (context, state) => const PerfilPage(),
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
