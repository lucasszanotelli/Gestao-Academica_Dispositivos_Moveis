import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../errors/app_exception.dart';

String? requiredText(String? value) =>
    value == null || value.trim().isEmpty ? 'Preencha este campo.' : null;
double? parseDecimal(String value) =>
    double.tryParse(value.trim().replaceAll(',', '.'));
String? gradeValidator(String? value, {bool optional = false}) {
  if (optional && (value ?? '').trim().isEmpty) return null;
  final n = parseDecimal(value ?? '');
  return n == null || !n.isFinite || n < 0 || n > 10
      ? 'Informe um valor entre 0 e 10.'
      : null;
}

String formatDate(DateTime value, {bool time = false}) =>
    DateFormat(time ? 'dd/MM/yyyy HH:mm' : 'dd/MM/yyyy', 'pt_BR').format(value);

Future<bool> confirmDelete(BuildContext context, String description) async =>
    await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirmar exclusão'),
        content: Text(description),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Excluir'),
          ),
        ],
      ),
    ) ??
    false;

Future<void> showEditor(BuildContext context, Widget child) => showDialog<void>(
  context: context,
  barrierDismissible: false,
  builder: (context) => child,
);

class EditorDialog extends StatefulWidget {
  const EditorDialog({
    super.key,
    required this.title,
    required this.children,
    required this.onSave,
  });
  final String title;
  final List<Widget> children;
  final Future<void> Function() onSave;
  @override
  State<EditorDialog> createState() => _EditorDialogState();
}

class _EditorDialogState extends State<EditorDialog> {
  final _form = GlobalKey<FormState>();
  bool _busy = false;
  String? _error;
  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await widget.onSave();
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Dados salvos.')));
        Navigator.pop(context);
      }
    } catch (error) {
      if (mounted) {
        setState(
          () => _error = error is AppException
              ? error.message
              : 'Não foi possível salvar. Tente novamente.',
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !_busy,
    child: AlertDialog(
      scrollable: true,
      title: Text(widget.title),
      content: SizedBox(
        width: 500,
        child: Form(
          key: _form,
          child: AbsorbPointer(
            absorbing: _busy,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final child in widget.children)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: child,
                  ),
                if (_error != null)
                  Text(
                    _error!,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _busy ? null : () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          onPressed: _busy ? null : _save,
          child: Text(_busy ? 'Salvando…' : 'Salvar'),
        ),
      ],
    ),
  );
}

class DateField extends StatelessWidget {
  const DateField({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.withTime = false,
  });
  final String label;
  final DateTime value;
  final ValueChanged<DateTime> onChanged;
  final bool withTime;
  @override
  Widget build(BuildContext context) => OutlinedButton.icon(
    icon: Icon(withTime ? Icons.event : Icons.date_range),
    label: Text('$label: ${formatDate(value, time: withTime)}'),
    onPressed: () async {
      final selected = await showDatePicker(
        context: context,
        initialDate: value,
        firstDate: DateTime(value.year < 1900 ? value.year : 1900),
        lastDate: DateTime(value.year > 2200 ? value.year : 2200, 12, 31),
      );
      if (selected == null || !context.mounted) return;
      if (!withTime) {
        onChanged(selected);
        return;
      }
      final time = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.fromDateTime(value),
      );
      if (time != null) {
        onChanged(
          DateTime(
            selected.year,
            selected.month,
            selected.day,
            time.hour,
            time.minute,
          ),
        );
      }
    },
  );
}

// Bloqueia cliques repetidos enquanto uma mutação está em andamento.
class RecordActions extends StatefulWidget {
  const RecordActions({
    super.key,
    required this.onEdit,
    required this.onDelete,
    this.onToggle,
    this.toggleLabel,
  });
  final VoidCallback onEdit;
  final Future<void> Function() onDelete;
  final Future<void> Function()? onToggle;
  final String? toggleLabel;
  @override
  State<RecordActions> createState() => _RecordActionsState();
}

class _RecordActionsState extends State<RecordActions> {
  bool _busy = false;
  @override
  Widget build(BuildContext context) => PopupMenuButton<String>(
    enabled: !_busy,
    tooltip: 'Ações do registro',
    itemBuilder: (context) => [
      const PopupMenuItem(value: 'edit', child: Text('Editar')),
      if (widget.onToggle != null)
        PopupMenuItem(value: 'toggle', child: Text(widget.toggleLabel!)),
      const PopupMenuItem(value: 'delete', child: Text('Excluir')),
    ],
    onSelected: (action) async {
      if (action == 'edit') {
        widget.onEdit();
        return;
      }
      setState(() => _busy = true);
      try {
        await (action == 'toggle' ? widget.onToggle!() : widget.onDelete());
      } catch (error) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                error is AppException
                    ? error.message
                    : 'Não foi possível concluir a operação. Tente novamente.',
              ),
            ),
          );
        }
      } finally {
        if (mounted) setState(() => _busy = false);
      }
    },
  );
}
