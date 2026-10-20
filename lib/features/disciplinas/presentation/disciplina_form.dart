import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/widgets/academic_forms.dart';
import '../domain/disciplina.dart';

class DisciplinaForm extends ConsumerStatefulWidget {
  const DisciplinaForm({super.key, required this.periodoId, this.disciplina});
  final int periodoId;
  final Disciplina? disciplina;
  @override
  ConsumerState<DisciplinaForm> createState() => _DisciplinaFormState();
}

class _DisciplinaFormState extends ConsumerState<DisciplinaForm> {
  late final _nome = TextEditingController(text: widget.disciplina?.nome);
  late final _professor = TextEditingController(
    text: widget.disciplina?.professor,
  );
  late final _carga = TextEditingController(
    text: widget.disciplina?.cargaHoraria?.toString(),
  );
  late final _media = TextEditingController(
    text: (widget.disciplina?.mediaMinima ?? 6).toString().replaceAll('.', ','),
  );
  late int _cor = widget.disciplina?.cor ?? 0xFF3949AB;
  static const _cores = {
    0xFF3949AB: 'Índigo',
    0xFF00695C: 'Verde',
    0xFFAD1457: 'Rosa',
    0xFF6A1B9A: 'Roxo',
    0xFFBF360C: 'Laranja',
    0xFF1565C0: 'Azul',
  };
  @override
  void dispose() {
    for (final c in [_nome, _professor, _carga, _media]) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => EditorDialog(
    title: widget.disciplina == null ? 'Nova disciplina' : 'Editar disciplina',
    children: [
      TextFormField(
        controller: _nome,
        decoration: const InputDecoration(labelText: 'Nome da disciplina'),
        validator: requiredText,
      ),
      TextFormField(
        controller: _professor,
        decoration: const InputDecoration(labelText: 'Professor (opcional)'),
      ),
      TextFormField(
        controller: _carga,
        keyboardType: TextInputType.number,
        decoration: const InputDecoration(
          labelText: 'Carga horária (opcional)',
        ),
        validator: (value) =>
            (value ?? '').trim().isEmpty ||
                (int.tryParse(value!.trim()) ?? 0) > 0
            ? null
            : 'Informe um número inteiro positivo.',
      ),
      TextFormField(
        controller: _media,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        decoration: const InputDecoration(
          labelText: 'Média mínima de aprovação',
        ),
        validator: gradeValidator,
      ),
      DropdownButtonFormField<int>(
        initialValue: _cor,
        decoration: const InputDecoration(labelText: 'Cor identificadora'),
        items: [
          for (final item in _cores.entries)
            DropdownMenuItem(value: item.key, child: Text(item.value)),
          if (!_cores.containsKey(_cor))
            DropdownMenuItem(value: _cor, child: const Text('Cor atual')),
        ],
        onChanged: (value) => setState(() => _cor = value!),
      ),
    ],
    onSave: () async {
      await ref
          .read(disciplinaRepositoryProvider)
          .salvar(
            Disciplina(
              id: widget.disciplina?.id,
              periodoId: widget.periodoId,
              nome: _nome.text,
              professor: _professor.text,
              cargaHoraria: int.tryParse(_carga.text.trim()),
              cor: _cor,
              mediaMinima: parseDecimal(_media.text)!,
            ),
          );
      if (mounted) atualizarDados(ref);
    },
  );
}
