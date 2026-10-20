import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/widgets/academic_forms.dart';
import '../domain/periodo_letivo.dart';

class PeriodoForm extends ConsumerStatefulWidget {
  const PeriodoForm({super.key, this.periodo});
  final PeriodoLetivo? periodo;
  @override
  ConsumerState<PeriodoForm> createState() => _PeriodoFormState();
}

class _PeriodoFormState extends ConsumerState<PeriodoForm> {
  late final _nome = TextEditingController(text: widget.periodo?.nome);
  late DateTime _inicio = widget.periodo?.dataInicio ?? DateTime.now();
  late DateTime _fim =
      widget.periodo?.dataFim ?? _inicio.add(const Duration(days: 120));
  late bool _ativo = widget.periodo?.ativo ?? true;
  @override
  void dispose() {
    _nome.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => EditorDialog(
    title: widget.periodo == null ? 'Novo período' : 'Editar período',
    children: [
      TextFormField(
        controller: _nome,
        decoration: const InputDecoration(labelText: 'Nome do período'),
        validator: requiredText,
        textCapitalization: TextCapitalization.sentences,
      ),
      DateField(
        label: 'Início',
        value: _inicio,
        onChanged: (value) => setState(() => _inicio = value),
      ),
      DateField(
        label: 'Término',
        value: _fim,
        onChanged: (value) => setState(() => _fim = value),
      ),
      SwitchListTile(
        contentPadding: EdgeInsets.zero,
        title: const Text('Período ativo'),
        subtitle: const Text('Ao ativar, o período anterior será desativado.'),
        value: _ativo,
        onChanged: (value) => setState(() => _ativo = value),
      ),
    ],
    onSave: () async {
      await ref
          .read(periodoRepositoryProvider)
          .salvar(
            PeriodoLetivo(
              id: widget.periodo?.id,
              nome: _nome.text,
              dataInicio: _inicio,
              dataFim: _fim,
              ativo: _ativo,
            ),
          );
      if (mounted) atualizarDados(ref);
    },
  );
}
