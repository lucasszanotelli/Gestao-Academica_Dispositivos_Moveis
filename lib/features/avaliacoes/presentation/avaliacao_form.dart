import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/widgets/academic_forms.dart';
import '../../disciplinas/domain/disciplina.dart';
import '../domain/avaliacao.dart';

class AvaliacaoForm extends ConsumerStatefulWidget {
  const AvaliacaoForm({
    super.key,
    required this.disciplinas,
    this.disciplinaId,
    this.avaliacao,
    this.dataInicial,
  });
  final List<Disciplina> disciplinas;
  final int? disciplinaId;
  final Avaliacao? avaliacao;
  final DateTime? dataInicial;
  @override
  ConsumerState<AvaliacaoForm> createState() => _AvaliacaoFormState();
}

class _AvaliacaoFormState extends ConsumerState<AvaliacaoForm> {
  late final _titulo = TextEditingController(text: widget.avaliacao?.titulo);
  late final _peso = TextEditingController(
    text: (widget.avaliacao?.peso ?? 1).toString().replaceAll('.', ','),
  );
  late final _nota = TextEditingController(
    text: widget.avaliacao?.nota?.toString().replaceAll('.', ','),
  );
  late int? _disciplina =
      widget.avaliacao?.disciplinaId ??
      widget.disciplinaId ??
      widget.disciplinas.firstOrNull?.id;
  late TipoAvaliacao _tipo = widget.avaliacao?.tipo ?? TipoAvaliacao.prova;
  late DateTime _data =
      widget.avaliacao?.dataAvaliacao ??
      widget.dataInicial ??
      DateTime.now().add(const Duration(days: 1));
  @override
  void dispose() {
    for (final c in [_titulo, _peso, _nota]) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => EditorDialog(
    title: widget.avaliacao == null ? 'Nova avaliação' : 'Editar avaliação',
    children: [
      TextFormField(
        controller: _titulo,
        decoration: const InputDecoration(labelText: 'Nome da avaliação'),
        validator: requiredText,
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
      DropdownButtonFormField<TipoAvaliacao>(
        initialValue: _tipo,
        isExpanded: true,
        decoration: const InputDecoration(labelText: 'Tipo de avaliação'),
        items: [
          for (final t in TipoAvaliacao.values)
            DropdownMenuItem(value: t, child: Text(t.label)),
        ],
        onChanged: (value) => setState(() => _tipo = value!),
      ),
      DateField(
        label: 'Realização',
        value: _data,
        withTime: true,
        onChanged: (value) => setState(() => _data = value),
      ),
      TextFormField(
        controller: _peso,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        decoration: const InputDecoration(labelText: 'Peso'),
        validator: (value) {
          final n = parseDecimal(value ?? '');
          return n == null || !n.isFinite || n <= 0
              ? 'Informe um peso maior que zero.'
              : null;
        },
      ),
      TextFormField(
        controller: _nota,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        decoration: const InputDecoration(
          labelText: 'Nota (opcional)',
          helperText: 'Deixe vazio enquanto a nota não estiver disponível.',
        ),
        validator: (value) => gradeValidator(value, optional: true),
      ),
    ],
    onSave: () async {
      await ref
          .read(avaliacaoRepositoryProvider)
          .salvar(
            Avaliacao(
              id: widget.avaliacao?.id,
              disciplinaId: _disciplina!,
              titulo: _titulo.text,
              tipo: _tipo,
              dataAvaliacao: _data,
              peso: parseDecimal(_peso.text)!,
              nota: _nota.text.trim().isEmpty ? null : parseDecimal(_nota.text),
            ),
          );
      if (mounted) atualizarDados(ref);
    },
  );
}
