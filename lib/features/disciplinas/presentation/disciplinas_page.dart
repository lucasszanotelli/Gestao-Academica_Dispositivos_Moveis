import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/providers.dart';
import '../../../core/widgets/academic_forms.dart';
import '../../../core/widgets/async_content.dart';
import '../../../core/widgets/feature_page.dart';
import 'disciplina_form.dart';

class DisciplinasPage extends ConsumerStatefulWidget {
  const DisciplinasPage({super.key, this.periodoId});
  final int? periodoId;

  @override
  ConsumerState<DisciplinasPage> createState() => _DisciplinasPageState();
}

class _DisciplinasPageState extends ConsumerState<DisciplinasPage> {
  int? _periodoSelecionadoId;

  @override
  Widget build(BuildContext context) {
    final periodoId = widget.periodoId;
    if (periodoId != null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Consultar período')),
        body: SafeArea(
          child: _list(periodoId, titulo: 'Disciplinas do período'),
        ),
      );
    }

    return AsyncContent(
      value: ref.watch(periodosProvider),
      onRetry: () => ref.invalidate(periodosProvider),
      builder: (periodos) {
        if (periodos.isEmpty) {
          return const FeaturePage(
            icon: Icons.menu_book_outlined,
            title: 'Suas disciplinas',
            description:
                'Cadastre um período em Períodos letivos, no menu superior.',
          );
        }

        final periodo =
            periodos.where((p) => p.id == _periodoSelecionadoId).firstOrNull ??
            periodos.where((p) => p.ativo).firstOrNull ??
            periodos.first;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
              child: InputDecorator(
                decoration: const InputDecoration(labelText: 'Período letivo'),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<int>(
                    value: periodo.id,
                    isExpanded: true,
                    isDense: true,
                    items: [
                      for (final p in periodos)
                        DropdownMenuItem(
                          value: p.id,
                          child: Text(
                            p.ativo ? '${p.nome} (ativo)' : p.nome,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                    ],
                    onChanged: (id) =>
                        setState(() => _periodoSelecionadoId = id),
                  ),
                ),
              ),
            ),
            Expanded(child: _list(periodo.id!)),
          ],
        );
      },
    );
  }

  Widget _list(int id, {String? titulo}) => AsyncContent(
    value: ref.watch(disciplinasPeriodoProvider(id)),
    onRetry: () => ref.invalidate(disciplinasPeriodoProvider(id)),
    builder: (disciplinas) => ListView(
      key: ValueKey(id),
      padding: const EdgeInsets.all(16),
      children: [
        if (titulo != null) ...[
          Text(titulo, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 12),
        ],
        Align(
          alignment: Alignment.centerLeft,
          child: FilledButton.icon(
            onPressed: () => showEditor(context, DisciplinaForm(periodoId: id)),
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
