import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/providers.dart';
import '../../../core/widgets/academic_forms.dart';
import '../../../core/widgets/async_content.dart';
import '../../../core/widgets/feature_page.dart';
import 'periodo_form.dart';

class PeriodosPage extends ConsumerWidget {
  const PeriodosPage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
    appBar: AppBar(title: const Text('Períodos letivos')),
    floatingActionButton: FloatingActionButton.extended(
      onPressed: () => showEditor(context, const PeriodoForm()),
      icon: const Icon(Icons.add),
      label: const Text('Novo período'),
    ),
    body: SafeArea(
      child: AsyncContent(
        value: ref.watch(periodosProvider),
        onRetry: () => ref.invalidate(periodosProvider),
        builder: (periodos) {
          if (periodos.isEmpty) {
            return const FeaturePage(
              icon: Icons.school_outlined,
              title: 'Nenhum período cadastrado',
              description:
                  'Toque em Novo período para organizar seu primeiro semestre.',
            );
          }
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
            children: [
              for (final periodo in periodos)
                Card(
                  child: Column(
                    children: [
                      ListTile(
                        title: Text(periodo.nome),
                        subtitle: Text(
                          '${formatDate(periodo.dataInicio)} a ${formatDate(periodo.dataFim)}\n${periodo.ativo ? 'Período ativo' : 'Período inativo'}',
                        ),
                        leading: Icon(
                          periodo.ativo
                              ? Icons.check_circle_outline
                              : Icons.school_outlined,
                        ),
                        trailing: RecordActions(
                          onEdit: () => showEditor(
                            context,
                            PeriodoForm(periodo: periodo),
                          ),
                          toggleLabel: 'Selecionar como ativo',
                          onToggle: periodo.ativo
                              ? null
                              : () async {
                                  await ref
                                      .read(periodoRepositoryProvider)
                                      .selecionarAtivo(periodo.id!);
                                  if (context.mounted) atualizarDados(ref);
                                },
                          onDelete: () async {
                            if (!await confirmDelete(
                              context,
                              'Excluir “${periodo.nome}”? Todas as disciplinas, atividades, avaliações e notas vinculadas serão removidas permanentemente.',
                            )) {
                              return;
                            }
                            await ref
                                .read(periodoRepositoryProvider)
                                .excluir(
                                  periodo.id!,
                                  confirmarDadosVinculados: true,
                                );
                            if (context.mounted) {
                              atualizarDados(ref);
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    'Período e dados vinculados excluídos.',
                                  ),
                                ),
                              );
                            }
                          },
                        ),
                      ),
                      TextButton.icon(
                        onPressed: () =>
                            context.push('/periodos/${periodo.id}/disciplinas'),
                        icon: const Icon(Icons.menu_book),
                        label: const Text('Consultar disciplinas'),
                      ),
                    ],
                  ),
                ),
            ],
          );
        },
      ),
    ),
  );
}
