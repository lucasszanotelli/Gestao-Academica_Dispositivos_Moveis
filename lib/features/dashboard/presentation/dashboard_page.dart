import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../app/providers.dart';
import '../../auth/data/auth_controller.dart';
import '../../../core/widgets/async_content.dart';
import '../../../core/widgets/academic_forms.dart';
import '../../atividades/presentation/atividade_form.dart';
import '../../avaliacoes/presentation/avaliacao_form.dart';

class DashboardPage extends ConsumerWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final personalizado =
        ref.watch(configuracaoProvider).asData?.value.nomeUsuario ?? '';
    final nome = personalizado.isNotEmpty
        ? personalizado
        : ref.watch(authProvider).usuario?.displayName ?? '';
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
                  FilledButton.icon(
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
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            FilledButton.icon(
              onPressed: () => showEditor(context, const AtividadeForm()),
              icon: const Icon(Icons.add_task),
              label: const Text('Nova atividade'),
            ),
            AsyncContent(
              value: ref.watch(disciplinasAtivasProvider),
              onRetry: () => ref.invalidate(disciplinasAtivasProvider),
              builder: (disciplinas) => disciplinas.isEmpty
                  ? const SizedBox.shrink()
                  : FilledButton.icon(
                      onPressed: () => showEditor(
                        context,
                        AvaliacaoForm(disciplinas: disciplinas),
                      ),
                      icon: const Icon(Icons.fact_check_outlined),
                      label: const Text('Nova avaliação'),
                    ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('CR geral', style: theme.textTheme.titleLarge),
                const SizedBox(height: 8),
                AsyncContent(
                  value: ref.watch(crGeralProvider),
                  onRetry: () => ref.invalidate(crGeralProvider),
                  builder: (cr) => Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        cr.media == null
                            ? 'Ainda sem CR'
                            : '${NumberFormat('0.00', 'pt_BR').format(cr.media)} / 10',
                        style: theme.textTheme.headlineSmall,
                      ),
                      Text('Estimativa com ${cr.disciplinas} disciplina(s)'),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Próxima atividade', style: theme.textTheme.titleLarge),
                const SizedBox(height: 8),
                if (ref.watch(periodoAtivoProvider).asData?.value != null)
                  AsyncContent(
                    value: ref.watch(atividadesAtivasProvider),
                    onRetry: () => ref.invalidate(atividadesAtivasProvider),
                    builder: (atividades) {
                      final atividade = atividades
                          .where((a) => !a.concluida)
                          .firstOrNull;
                      if (atividade == null) {
                        return const Text(
                          'Nenhuma atividade pendente no período ativo.',
                        );
                      }
                      return AsyncContent(
                        value: ref.watch(disciplinasAtivasProvider),
                        onRetry: () =>
                            ref.invalidate(disciplinasAtivasProvider),
                        builder: (disciplinas) {
                          final disciplina = disciplinas
                              .where((d) => d.id == atividade.disciplinaId)
                              .firstOrNull;
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                atividade.titulo,
                                style: theme.textTheme.titleMedium,
                              ),
                              if (disciplina != null) Text(disciplina.nome),
                              Text(
                                'Entrega em ${formatDate(atividade.dataEntrega, time: true)}',
                              ),
                              if (atividade.atrasadaEm(DateTime.now()))
                                Text(
                                  'Atrasada',
                                  style: TextStyle(
                                    color: theme.colorScheme.error,
                                  ),
                                ),
                            ],
                          );
                        },
                      );
                    },
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),
      ],
    );
  }
}
