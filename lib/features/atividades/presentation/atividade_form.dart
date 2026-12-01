import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/widgets/academic_forms.dart';
import '../../disciplinas/domain/disciplina.dart';
import '../../periodos/domain/periodo_letivo.dart';
import '../domain/atividade.dart';

class AtividadeForm extends ConsumerStatefulWidget {
  const AtividadeForm({
    super.key,
    this.disciplinas = const [],
    this.disciplinaId,
    this.atividade,
    this.dataInicial,
  });
  final List<Disciplina> disciplinas;
  final int? disciplinaId;
  final Atividade? atividade;
  final DateTime? dataInicial;
  @override
  ConsumerState<AtividadeForm> createState() => _AtividadeFormState();
}

class _AtividadeFormState extends ConsumerState<AtividadeForm> {
  late final _titulo = TextEditingController(text: widget.atividade?.titulo);
  late final _descricao = TextEditingController(
    text: widget.atividade?.descricao,
  );
  int? _periodoId;
  late int? _disciplinaId =
      widget.atividade?.disciplinaId ?? widget.disciplinaId;
  late TipoAtividade _tipo = widget.atividade?.tipo ?? TipoAtividade.trabalho;
  late Prioridade _prioridade =
      widget.atividade?.prioridade ?? Prioridade.media;
  late DateTime _data =
      widget.atividade?.dataEntrega ??
      widget.dataInicial ??
      DateTime.now().add(const Duration(days: 1));
  @override
  void dispose() {
    _titulo.dispose();
    _descricao.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final criando = widget.atividade == null;
    final periodos = criando
        ? ref.watch(periodosProvider)
        : const AsyncData(<PeriodoLetivo>[]);
    final listaPeriodos = periodos.asData?.value ?? [];
    final periodoId =
        listaPeriodos.where((p) => p.id == _periodoId).firstOrNull?.id ??
        listaPeriodos.where((p) => p.ativo).firstOrNull?.id;
    final disciplinas = periodoId == null
        ? AsyncData(widget.disciplinas)
        : ref.watch(disciplinasPeriodoProvider(periodoId));
    final listaDisciplinas = disciplinas.asData?.value ?? <Disciplina>[];
    final disciplinaId =
        listaDisciplinas.where((d) => d.id == _disciplinaId).firstOrNull?.id ??
        listaDisciplinas.firstOrNull?.id;

    return EditorDialog(
      title: criando ? 'Nova atividade' : 'Editar atividade',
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
        if (criando)
          DropdownButtonFormField<int>(
            initialValue: periodoId,
            isExpanded: true,
            decoration: const InputDecoration(labelText: 'Período letivo'),
            disabledHint: Text(
              periodos.isLoading
                  ? 'Carregando períodos…'
                  : periodos.hasError
                  ? 'Falha ao carregar períodos'
                  : 'Nenhum período cadastrado',
              overflow: TextOverflow.ellipsis,
            ),
            items: [
              for (final p in listaPeriodos)
                DropdownMenuItem(
                  value: p.id,
                  child: Text(
                    p.ativo ? '${p.nome} (ativo)' : p.nome,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
            ],
            validator: (value) =>
                value == null ? 'Selecione um período.' : null,
            onChanged: listaPeriodos.isEmpty
                ? null
                : (id) => setState(() {
                    _periodoId = id;
                    _disciplinaId = null;
                  }),
          ),
        DropdownButtonFormField<int>(
          key: ValueKey(periodoId),
          initialValue: disciplinaId,
          isExpanded: true,
          decoration: const InputDecoration(labelText: 'Disciplina'),
          disabledHint: Text(
            disciplinas.isLoading
                ? 'Carregando disciplinas…'
                : disciplinas.hasError
                ? 'Falha ao carregar disciplinas'
                : criando && periodoId == null
                ? 'Selecione um período letivo'
                : 'Nenhuma disciplina no período',
            overflow: TextOverflow.ellipsis,
          ),
          items: [
            for (final d in listaDisciplinas)
              DropdownMenuItem(
                value: d.id,
                child: Text(d.nome, overflow: TextOverflow.ellipsis),
              ),
          ],
          validator: (value) =>
              value == null ? 'Selecione uma disciplina.' : null,
          onChanged: listaDisciplinas.isEmpty
              ? null
              : (id) => setState(() => _disciplinaId = id),
        ),
        if (periodos.hasError || disciplinas.hasError)
          TextButton(
            onPressed: () {
              if (periodos.hasError) ref.invalidate(periodosProvider);
              if (periodoId != null && disciplinas.hasError) {
                ref.invalidate(disciplinasPeriodoProvider(periodoId));
              }
            },
            child: const Text('Tentar novamente'),
          ),
        DropdownButtonFormField<TipoAtividade>(
          initialValue: _tipo,
          isExpanded: true,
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
          isExpanded: true,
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
                disciplinaId: disciplinaId!,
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
}
