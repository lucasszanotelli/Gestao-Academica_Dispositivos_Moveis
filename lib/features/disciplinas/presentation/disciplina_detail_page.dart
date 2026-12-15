import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/providers.dart';
import '../../../core/widgets/academic_forms.dart';
import '../../../core/widgets/async_content.dart';
import '../../../core/widgets/feature_page.dart';
import '../../atividades/presentation/atividade_card.dart';
import '../../atividades/presentation/atividade_form.dart';
import '../../avaliacoes/presentation/avaliacao_card.dart';
import '../../avaliacoes/presentation/avaliacao_form.dart';
import '../../avaliacoes/presentation/resultado_card.dart';
import '../../avaliacoes/presentation/simulador_notas_dialog.dart';
import 'disciplina_form.dart';

class DisciplinaDetailPage extends ConsumerWidget {
  const DisciplinaDetailPage({super.key, required this.id});
  final int id;
  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
    appBar: AppBar(title: const Text('Detalhes da disciplina')),
    body: SafeArea(
      child: AsyncContent(
        value: ref.watch(disciplinaProvider(id)),
        onRetry: () => ref.invalidate(disciplinaProvider(id)),
        builder: (d) {
          if (d == null) {
            return const FeaturePage(
              icon: Icons.search_off,
              title: 'Disciplina não encontrada',
              description: 'Ela pode ter sido excluída. Volte para consultar suas disciplinas.',
            );
          }
          return AsyncContent(
            value: ref.watch(disciplinasPeriodoProvider(d.periodoId)),
            onRetry: () =>
                ref.invalidate(disciplinasPeriodoProvider(d.periodoId)),
            builder: (disciplinas) => ListView(
              padding: const EdgeInsets.all(16),
              children: [
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(Icons.menu_book, color: Color(d.cor)),
                  title: Text(
                    d.nome,
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  subtitle: Text(
                    '${d.professor?.isNotEmpty == true ? d.professor : 'Professor não informado'}\nCarga horária: ${d.cargaHoraria == null ? 'não informada' : '${d.cargaHoraria} h'}',
                  ),
                  trailing: RecordActions(
                    onEdit: () => showEditor(
                      context,
                      DisciplinaForm(periodoId: d.periodoId, disciplina: d),
                    ),
                    onDelete: () async {
                      if (!await confirmDelete(
                        context,
                        'Excluir “${d.nome}”? Todas as atividades, avaliações e notas desta disciplina serão removidas permanentemente.',
                      )) {
                        return;
                      }
                      await ref.read(disciplinaRepositoryProvider).excluir(id);
                      if (context.mounted) {
                        atualizarDados(ref);
                        context.pop();
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'Disciplina e dados vinculados excluídos.',
                            ),
                          ),
                        );
                      }
                    },
                  ),
                ),
                AsyncContent(
                  value: ref.watch(avaliacoesDisciplinaProvider(id)),
                  onRetry: () =>
                      ref.invalidate(avaliacoesDisciplinaProvider(id)),
                  builder: (avaliacoes) => Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      ResultadoCard(
                        avaliacoes: avaliacoes,
                        mediaMinima: d.mediaMinima,
                      ),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: TextButton.icon(
                          onPressed: () => showDialog<void>(
                            context: context,
                            builder: (context) => SimuladorNotasDialog(
                              avaliacoes: avaliacoes,
                              mediaMinima: d.mediaMinima,
                            ),
                          ),
                          icon: const Icon(Icons.calculate_outlined),
                          label: const Text('Simular notas'),
                        ),
                      ),
                      const SizedBox(height: 20),
                      Text(
                        'Avaliações e notas',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      Wrap(
                        spacing: 8,
                        children: [
                          TextButton.icon(
                            onPressed: () => showEditor(
                              context,
                              AvaliacaoForm(
                                disciplinas: disciplinas,
                                disciplinaId: id,
                              ),
                            ),
                            icon: const Icon(Icons.add),
                            label: const Text('Nova avaliação'),
                          ),
                          TextButton(
                            onPressed: () =>
                                context.push('/disciplinas/$id/avaliacoes'),
                            child: const Text('Ver avaliações'),
                          ),
                        ],
                      ),
                      if (avaliacoes.isEmpty)
                        const Text('Nenhuma avaliação cadastrada.'),
                      for (final a in avaliacoes)
                        AvaliacaoCard(
                          key: ValueKey(a.id),
                          avaliacao: a,
                          mostrarMenu: false,
                          disciplinas: disciplinas,
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  'Atividades',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton.icon(
                    onPressed: () =>
                        showEditor(context, AtividadeForm(disciplinaId: id)),
                    icon: const Icon(Icons.add),
                    label: const Text('Nova atividade'),
                  ),
                ),
                AsyncContent(
                  value: ref.watch(atividadesDisciplinaProvider(id)),
                  onRetry: () =>
                      ref.invalidate(atividadesDisciplinaProvider(id)),
                  builder: (atividades) => Column(
                    children: [
                      if (atividades.isEmpty)
                        const Text('Nenhuma atividade cadastrada.'),
                      for (final a in atividades)
                        AtividadeCard(
                          key: ValueKey(a.id),
                          atividade: a,
                          concluirComCheckbox: true,
                          disciplinas: disciplinas,
                        ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    ),
  );
}
