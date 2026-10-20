import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/widgets/academic_forms.dart';
import '../../disciplinas/domain/disciplina.dart';
import '../domain/atividade.dart';
import 'atividade_form.dart';

class AtividadeCard extends ConsumerWidget {
  const AtividadeCard({
    super.key,
    required this.atividade,
    required this.disciplinas,
  });
  final Atividade atividade;
  final List<Disciplina> disciplinas;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final a = atividade;
    final disciplina = disciplinas
        .where((d) => d.id == a.disciplinaId)
        .firstOrNull;
    final status = a.concluida
        ? 'Concluída'
        : a.atrasadaEm(DateTime.now())
        ? 'Atrasada'
        : 'Pendente';
    return Card(
      child: ListTile(
        leading: Icon(
          a.concluida
              ? Icons.task_alt
              : status == 'Atrasada'
              ? Icons.warning_amber
              : Icons.assignment_outlined,
          color: status == 'Atrasada'
              ? Theme.of(context).colorScheme.error
              : null,
        ),
        title: Text(a.titulo),
        subtitle: Text(
          '${disciplina?.nome ?? 'Disciplina'} • ${a.tipo.label}\n${formatDate(a.dataEntrega, time: true)}\n$status • Prioridade ${a.prioridade.label.toLowerCase()}${a.dataConclusao == null ? '' : '\nConcluída em ${formatDate(a.dataConclusao!, time: true)}'}${a.descricao.isEmpty ? '' : '\n${a.descricao}'}',
        ),
        onTap: () => showEditor(
          context,
          AtividadeForm(disciplinas: disciplinas, atividade: a),
        ),
        trailing: RecordActions(
          onEdit: () => showEditor(
            context,
            AtividadeForm(disciplinas: disciplinas, atividade: a),
          ),
          toggleLabel: a.concluida
              ? 'Reabrir atividade'
              : 'Marcar como concluída',
          onToggle: () async {
            await ref
                .read(atividadeRepositoryProvider)
                .salvar(a.comConclusao(a.concluida ? null : DateTime.now()));
            if (context.mounted) {
              atualizarDados(ref);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    a.concluida
                        ? 'Atividade reaberta.'
                        : 'Atividade concluída.',
                  ),
                ),
              );
            }
          },
          onDelete: () async {
            if (!await confirmDelete(
              context,
              'Excluir a atividade “${a.titulo}” permanentemente?',
            )) {
              return;
            }
            await ref.read(atividadeRepositoryProvider).excluir(a.id!);
            if (context.mounted) {
              atualizarDados(ref);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Atividade excluída.')),
              );
            }
          },
        ),
      ),
    );
  }
}
