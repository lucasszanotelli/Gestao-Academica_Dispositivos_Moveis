import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/providers.dart';
import '../../../core/widgets/async_content.dart';
import '../../../core/widgets/academic_forms.dart';
import '../../atividades/presentation/atividade_form.dart';
import '../../avaliacoes/presentation/avaliacao_form.dart';

class DashboardPage extends ConsumerWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final nome =
        ref.watch(configuracaoProvider).asData?.value.nomeUsuario ?? '';
    final theme = Theme.of(context);
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        Text(
          nome.isEmpty ? 'Olá, estudante!' : 'Olá, $nome!',
          style: theme.textTheme.headlineMedium,
        ),
        const SizedBox(height: 8),
        Text(
          'Seu semestre começa com organização.',
          style: theme.textTheme.bodyLarge,
        ),
        const SizedBox(height: 24),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: AsyncContent(
              value: ref.watch(periodoAtivoProvider),
              onRetry: () => ref.invalidate(periodoAtivoProvider),
              builder: (periodo) => Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.school_outlined,
                    size: 36,
                    color: theme.colorScheme.primary,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    periodo?.nome ?? 'Nenhum período ativo',
                    style: theme.textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Crie seus períodos, selecione o ativo e organize as disciplinas de cada semestre.',
                  ),
                  const SizedBox(height: 16),
                  FilledButton.tonalIcon(
                    onPressed: () => context.push('/periodos'),
                    icon: const Icon(Icons.date_range),
                    label: const Text('Períodos letivos'),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 24),
        Text(
          'Um lugar para sua vida acadêmica',
          style: theme.textTheme.titleLarge,
        ),
        const SizedBox(height: 12),
        const Text(
          'Acesse suas disciplinas para registrar avaliações e acompanhar as médias. Organize as entregas na aba Atividades.',
        ),
        const SizedBox(height: 24),
        AsyncContent(
          value: ref.watch(disciplinasAtivasProvider),
          onRetry: () => ref.invalidate(disciplinasAtivasProvider),
          builder: (disciplinas) => disciplinas.isEmpty
              ? const Text(
                  'Cadastre uma disciplina no período ativo para usar os atalhos de atividades e avaliações.',
                )
              : Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    FilledButton.tonalIcon(
                      onPressed: () => showEditor(
                        context,
                        AtividadeForm(disciplinas: disciplinas),
                      ),
                      icon: const Icon(Icons.add_task),
                      label: const Text('Nova atividade'),
                    ),
                    FilledButton.tonalIcon(
                      onPressed: () => showEditor(
                        context,
                        AvaliacaoForm(disciplinas: disciplinas),
                      ),
                      icon: const Icon(Icons.fact_check_outlined),
                      label: const Text('Nova avaliação'),
                    ),
                  ],
                ),
        ),
      ],
    );
  }
}
