import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/widgets/academic_forms.dart';
import '../../../core/widgets/async_content.dart';
import '../../../core/widgets/feature_page.dart';
import 'atividade_card.dart';
import 'atividade_form.dart';

class AtividadesPage extends ConsumerWidget {
  const AtividadesPage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) => AsyncContent(
    value: ref.watch(disciplinasAtivasProvider),
    onRetry: () => ref.invalidate(disciplinasAtivasProvider),
    builder: (disciplinas) {
      if (disciplinas.isEmpty) {
        return const FeaturePage(
          icon: Icons.checklist,
          title: 'Atividades acadêmicas',
          description: 'Cadastre uma disciplina no período ativo para adicionar atividades.',
        );
      }
      return AsyncContent(
        value: ref.watch(atividadesAtivasProvider),
        onRetry: () => ref.invalidate(atividadesAtivasProvider),
        builder: (atividades) => ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              'Atividades acadêmicas',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerLeft,
              child: FilledButton.icon(
                onPressed: () => showEditor(
                  context,
                  AtividadeForm(disciplinas: disciplinas),
                ),
                icon: const Icon(Icons.add),
                label: const Text('Nova atividade'),
              ),
            ),
            if (atividades.isEmpty)
              const Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'Nenhuma atividade cadastrada. Adicione uma entrega ou leitura.',
                ),
              ),
            for (final atividade in atividades)
              AtividadeCard(
                key: ValueKey(atividade.id),
                atividade: atividade,
                disciplinas: disciplinas,
              ),
          ],
        ),
      );
    },
  );
}
