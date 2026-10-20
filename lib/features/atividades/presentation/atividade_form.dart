import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/widgets/academic_forms.dart';
import '../../disciplinas/domain/disciplina.dart';
import '../domain/atividade.dart';

class AtividadeForm extends ConsumerStatefulWidget {
  const AtividadeForm({
    super.key,
    required this.disciplinas,
    this.disciplinaId,
    this.atividade,
  });
  final List<Disciplina> disciplinas;
  final int? disciplinaId;
  final Atividade? atividade;
  @override
  ConsumerState<AtividadeForm> createState() => _AtividadeFormState();
}

class _AtividadeFormState extends ConsumerState<AtividadeForm> {
  late final _titulo = TextEditingController(text: widget.atividade?.titulo);
  late final _descricao = TextEditingController(
    text: widget.atividade?.descricao,
  );
  late int? _disciplina =
      widget.atividade?.disciplinaId ??
      widget.disciplinaId ??
      widget.disciplinas.firstOrNull?.id;
  late TipoAtividade _tipo = widget.atividade?.tipo ?? TipoAtividade.trabalho;
  late Prioridade _prioridade =
      widget.atividade?.prioridade ?? Prioridade.media;
  late DateTime _data =
      widget.atividade?.dataEntrega ??
      DateTime.now().add(const Duration(days: 1));
  @override
  void dispose() {
    _titulo.dispose();
    _descricao.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => EditorDialog(
    title: widget.atividade == null ? 'Nova atividade' : 'Editar atividade',
    children: [
      TextFormField(
        controller: _titulo,
        decoration: const InputDecoration(labelText: 'Título da atividade'),
        validator: requiredText,
      ),
      TextFormField(
        controller: _descricao,
        decoration: const InputDecoration(labelText: 'Descrição (opcional)'),
        minLines: 2,
        maxLines: 4,
      ),
      DropdownButtonFormField<int>(
        initialValue: _disciplina,
        isExpanded: true,
        decoration: const InputDecoration(labelText: 'Disciplina'),
        items: [
          for (final d in widget.disciplinas)
            DropdownMenuItem(value: d.id, child: Text(d.nome)),
        ],
        validator: (value) =>
            value == null ? 'Cadastre e selecione uma disciplina.' : null,
        onChanged: (value) => setState(() => _disciplina = value),
      ),
      DropdownButtonFormField<TipoAtividade>(
        initialValue: _tipo,
        decoration: const InputDecoration(labelText: 'Tipo de atividade'),
        items: [
          for (final t in TipoAtividade.values)
            DropdownMenuItem(value: t, child: Text(t.label)),
        ],
        onChanged: (value) => setState(() => _tipo = value!),
      ),
      DateField(
        label: 'Entrega',
        value: _data,
        withTime: true,
        onChanged: (value) => setState(() => _data = value),
      ),
      DropdownButtonFormField<Prioridade>(
        initialValue: _prioridade,
        decoration: const InputDecoration(labelText: 'Prioridade'),
        items: [
          for (final p in Prioridade.values)
            DropdownMenuItem(value: p, child: Text(p.label)),
        ],
        onChanged: (value) => setState(() => _prioridade = value!),
      ),
    ],
    onSave: () async {
      await ref
          .read(atividadeRepositoryProvider)
          .salvar(
            Atividade(
              id: widget.atividade?.id,
              disciplinaId: _disciplina!,
              titulo: _titulo.text,
              descricao: _descricao.text,
              tipo: _tipo,
              dataEntrega: _data,
              prioridade: _prioridade,
              concluida: widget.atividade?.concluida ?? false,
              dataConclusao: widget.atividade?.dataConclusao,
            ),
          );
      if (mounted) atualizarDados(ref);
    },
  );
}
