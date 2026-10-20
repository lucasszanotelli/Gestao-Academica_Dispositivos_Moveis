import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/widgets/academic_forms.dart';
import '../../../core/widgets/async_content.dart';
import '../../../core/widgets/feature_page.dart';
import 'avaliacao_form.dart';
import 'avaliacao_card.dart';
import 'resultado_card.dart';

class AvaliacoesPage extends ConsumerWidget {
  const AvaliacoesPage({super.key, required this.disciplinaId});
  final int disciplinaId;
  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
    appBar: AppBar(title: const Text('Avaliações e notas')),
    body: SafeArea(
      child: AsyncContent(
        value: ref.watch(disciplinaProvider(disciplinaId)),
        onRetry: () => ref.invalidate(disciplinaProvider(disciplinaId)),
        builder: (d) {
          if (d == null) {
            return const FeaturePage(
              icon: Icons.search_off,
              title: 'Disciplina não encontrada',
              description: 'Volte para a lista de disciplinas.',
            );
          }
          return AsyncContent(
            value: ref.watch(disciplinasPeriodoProvider(d.periodoId)),
            onRetry: () =>
                ref.invalidate(disciplinasPeriodoProvider(d.periodoId)),
            builder: (disciplinas) => AsyncContent(
              value: ref.watch(avaliacoesDisciplinaProvider(disciplinaId)),
              onRetry: () =>
                  ref.invalidate(avaliacoesDisciplinaProvider(disciplinaId)),
              builder: (avaliacoes) => ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Text(d.nome, style: Theme.of(context).textTheme.titleLarge),
                  ResultadoCard(
                    avaliacoes: avaliacoes,
                    mediaMinima: d.mediaMinima,
                  ),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: FilledButton.icon(
                      onPressed: () => showEditor(
                        context,
                        AvaliacaoForm(
                          disciplinas: disciplinas,
                          disciplinaId: disciplinaId,
                        ),
                      ),
                      icon: const Icon(Icons.add),
                      label: const Text('Nova avaliação'),
                    ),
                  ),
                  if (avaliacoes.isEmpty)
                    const Padding(
                      padding: EdgeInsets.all(24),
                      child: Text('Nenhuma avaliação cadastrada.'),
                    ),
                  for (final a in avaliacoes)
                    AvaliacaoCard(
                      key: ValueKey(a.id),
                      avaliacao: a,
                      disciplinas: disciplinas,
                    ),
                ],
              ),
            ),
          );
        },
      ),
    ),
  );
}
