import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/errors/app_exception.dart';
import '../../../core/widgets/academic_forms.dart';
import '../../disciplinas/domain/disciplina.dart';
import '../domain/atividade.dart';
import 'atividade_form.dart';

class AtividadeCard extends ConsumerStatefulWidget {
  const AtividadeCard({
    super.key,
    required this.atividade,
    required this.disciplinas,
    this.concluirComCheckbox = false,
  });
  final Atividade atividade;
  final List<Disciplina> disciplinas;
  final bool concluirComCheckbox;

  @override
  ConsumerState<AtividadeCard> createState() => _AtividadeCardState();
}

class _AtividadeCardState extends ConsumerState<AtividadeCard> {
  bool _salvandoConclusao = false;

  Future<void> _alterarConclusao(bool concluida) async {
    final atividade = widget.atividade;
    if (_salvandoConclusao || atividade.concluida == concluida) return;
    final mensageiro = ScaffoldMessenger.of(context);
    setState(() => _salvandoConclusao = true);
    try {
      await ref
          .read(atividadeRepositoryProvider)
          .salvar(atividade.comConclusao(concluida ? DateTime.now() : null));
      if (!mounted) return;
      atualizarDados(ref);
      mensageiro.showSnackBar(
        SnackBar(
          content: Text(
            concluida ? 'Atividade concluída.' : 'Atividade reaberta.',
          ),
        ),
      );
    } catch (error) {
      if (!mounted) return;
      mensageiro.showSnackBar(
        SnackBar(
          content: Text(
            error is AppException
                ? error.message
                : 'Não foi possível atualizar a atividade. Tente novamente.',
          ),
        ),
      );
    } finally {
      if (mounted) setState(() => _salvandoConclusao = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final a = widget.atividade;
    final disciplinas = widget.disciplinas;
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
        onTap: _salvandoConclusao
            ? null
            : () => showEditor(
                context,
                AtividadeForm(disciplinas: disciplinas, atividade: a),
              ),
        trailing: widget.concluirComCheckbox
            ? Tooltip(
                message: a.concluida
                    ? 'Reabrir atividade'
                    : 'Marcar como concluída',
                child: Checkbox(
                  value: a.concluida,
                  semanticLabel: 'Conclusão de ${a.titulo}',
                  onChanged: _salvandoConclusao
                      ? null
                      : (value) => _alterarConclusao(value!),
                ),
              )
            : RecordActions(
                onEdit: () => showEditor(
                  context,
                  AtividadeForm(disciplinas: disciplinas, atividade: a),
                ),
                toggleLabel: a.concluida
                    ? 'Reabrir atividade'
                    : 'Marcar como concluída',
                onToggle: () => _alterarConclusao(!a.concluida),
                onDelete: () async {
                  if (!await confirmDelete(
                    context,
                    'Excluir a atividade “${a.titulo}” permanentemente?',
                  )) {
                    return;
                  }
                  if (!mounted) return;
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
