import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/widgets/academic_forms.dart';
import '../../disciplinas/domain/disciplina.dart';
import '../domain/avaliacao.dart';
import 'avaliacao_form.dart';

class AvaliacaoCard extends ConsumerWidget {
  const AvaliacaoCard({
    super.key,
    required this.avaliacao,
    required this.disciplinas,
    this.mostrarMenu = true,
  });
  final Avaliacao avaliacao;
  final List<Disciplina> disciplinas;
  final bool mostrarMenu;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final a = avaliacao;
    return Card(
      child: ListTile(
        leading: const Icon(Icons.fact_check_outlined),
        title: Text(a.titulo),
        subtitle: Text(
          '${a.tipo.label} • ${formatDate(a.dataAvaliacao, time: true)}\nPeso: ${a.peso} • ${a.nota == null ? 'Nota pendente' : 'Nota: ${a.nota}'}',
        ),
        onTap: () => showEditor(
          context,
          AvaliacaoForm(disciplinas: disciplinas, avaliacao: a),
        ),
        trailing: !mostrarMenu
            ? null
            : RecordActions(
                onEdit: () => showEditor(
                  context,
                  AvaliacaoForm(disciplinas: disciplinas, avaliacao: a),
                ),
                onDelete: () async {
                  if (!await confirmDelete(
                    context,
                    'Excluir “${a.titulo}” e sua nota permanentemente?',
                  )) {
                    return;
                  }
                  await ref.read(avaliacaoRepositoryProvider).excluir(a.id!);
                  if (context.mounted) {
                    atualizarDados(ref);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Avaliação e nota excluídas.'),
                      ),
                    );
                  }
                },
              ),
      ),
    );
  }
}
