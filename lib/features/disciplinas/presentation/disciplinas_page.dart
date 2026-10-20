import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/providers.dart';
import '../../../core/widgets/academic_forms.dart';
import '../../../core/widgets/async_content.dart';
import '../../../core/widgets/feature_page.dart';
import 'disciplina_form.dart';

class DisciplinasPage extends ConsumerWidget {
  const DisciplinasPage({super.key, this.periodoId});
  final int? periodoId;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final body = periodoId == null
        ? AsyncContent(
            value: ref.watch(periodoAtivoProvider),
            onRetry: () => ref.invalidate(periodoAtivoProvider),
            builder: (periodo) => periodo == null
                ? const FeaturePage(
                    icon: Icons.menu_book_outlined,
                    title: 'Suas disciplinas',
                    description: 'Crie ou selecione um período ativo em Períodos letivos, no menu superior.',
                  )
                : _list(context, ref, periodo.id!, periodo.nome),
          )
        : _list(context, ref, periodoId!, 'Disciplinas do período');
    return periodoId == null
        ? body
        : Scaffold(
            appBar: AppBar(title: const Text('Consultar período')),
            body: SafeArea(child: body),
          );
  }

  Widget _list(BuildContext context, WidgetRef ref, int id, String nome) =>
      AsyncContent(
        value: ref.watch(disciplinasPeriodoProvider(id)),
        onRetry: () => ref.invalidate(disciplinasPeriodoProvider(id)),
        builder: (disciplinas) => ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(nome, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerLeft,
              child: FilledButton.icon(
                onPressed: () =>
                    showEditor(context, DisciplinaForm(periodoId: id)),
                icon: const Icon(Icons.add),
                label: const Text('Nova disciplina'),
              ),
            ),
            if (disciplinas.isEmpty)
              const Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'Nenhuma disciplina cadastrada. Adicione a primeira para começar.',
                ),
              ),
            for (final disciplina in disciplinas)
              Card(
                child: ListTile(
                  leading: Icon(
                    Icons.menu_book_outlined,
                    color: Color(disciplina.cor),
                  ),
                  title: Text(disciplina.nome),
                  subtitle: Text(
                    disciplina.professor?.isNotEmpty == true
                        ? disciplina.professor!
                        : 'Professor não informado',
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push('/disciplinas/${disciplina.id}'),
                ),
              ),
          ],
        ),
      );
}
