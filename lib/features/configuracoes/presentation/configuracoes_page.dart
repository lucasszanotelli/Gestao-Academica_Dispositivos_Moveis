import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/errors/app_exception.dart';
import '../../../core/widgets/async_content.dart';
import '../../../core/widgets/app_logo.dart';
import '../domain/configuracao.dart';
import '../../auth/presentation/conta_google_card.dart';

class ConfiguracoesPage extends ConsumerWidget {
  const ConfiguracoesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
    appBar: AppBar(title: const Text('Configurações')),
    body: SafeArea(
      child: ListView(
        children: [
          const Padding(padding: EdgeInsets.all(16), child: ContaGoogleCard()),
          AsyncContent(
            value: ref.watch(configuracaoProvider),
            onRetry: () => ref.invalidate(configuracaoProvider),
            builder: (settings) =>
                _SettingsForm(key: ObjectKey(settings), settings: settings),
          ),
        ],
      ),
    ),
  );
}

class _SettingsForm extends ConsumerStatefulWidget {
  const _SettingsForm({super.key, required this.settings});
  final Configuracao settings;

  @override
  ConsumerState<_SettingsForm> createState() => _SettingsFormState();
}

class _SettingsFormState extends ConsumerState<_SettingsForm> {
  late final _nome = TextEditingController(text: widget.settings.nomeUsuario);
  late TemaApp _tema = widget.settings.tema;
  late bool _notificacoesAtivas = widget.settings.notificacoesAtivas;
  late int _antecedencia = widget.settings.antecedenciaLembrete;
  bool _saving = false;

  @override
  void dispose() {
    _nome.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    try {
      if (_notificacoesAtivas) {
        final autorizado = await ref
            .read(lembretesLocaisProvider)
            .solicitarPermissao();
        if (!mounted) return;
        if (!autorizado) {
          setState(() => _notificacoesAtivas = false);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'Permita as notificações nas configurações do aparelho para ativar os lembretes.',
              ),
            ),
          );
          return;
        }
      }
      await ref
          .read(configuracaoProvider.notifier)
          .salvar(
            Configuracao(
              nomeUsuario: _nome.text,
              dataNascimento: widget.settings.dataNascimento,
              instituicao: widget.settings.instituicao,
              tema: _tema,
              notificacoesAtivas: _notificacoesAtivas,
              antecedenciaLembrete: _antecedencia,
            ),
          );
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Preferências salvas.')));
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              error is AppException
                  ? error.message
                  : 'Não foi possível salvar. Tente novamente.',
            ),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(24),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Do seu jeito', style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: 24),
        TextField(
          controller: _nome,
          enabled: !_saving,
          textCapitalization: TextCapitalization.words,
          maxLength: 80,
          decoration: const InputDecoration(
            labelText: 'Nome de exibição',
            hintText: 'Como podemos chamar você?',
          ),
        ),
        const SizedBox(height: 16),
        DropdownButtonFormField<TemaApp>(
          initialValue: _tema,
          decoration: const InputDecoration(labelText: 'Aparência'),
          items: const [
            DropdownMenuItem(
              value: TemaApp.automatico,
              child: Text('Automático (sistema)'),
            ),
            DropdownMenuItem(value: TemaApp.claro, child: Text('Claro')),
            DropdownMenuItem(value: TemaApp.escuro, child: Text('Escuro')),
          ],
          onChanged: _saving ? null : (value) => setState(() => _tema = value!),
        ),
        const SizedBox(height: 24),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          secondary: const Icon(Icons.notifications_none),
          title: const Text('Lembretes locais'),
          subtitle: Text(
            ref.read(lembretesLocaisProvider).disponivel
                ? 'Receba avisos sobre entregas e avaliações.'
                : 'Disponível no Android e no iOS.',
          ),
          value: _notificacoesAtivas,
          onChanged: _saving || !ref.read(lembretesLocaisProvider).disponivel
              ? null
              : (value) => setState(() => _notificacoesAtivas = value),
        ),
        if (_notificacoesAtivas) ...[
          const SizedBox(height: 12),
          DropdownButtonFormField<int>(
            initialValue: _antecedencia,
            decoration: const InputDecoration(
              labelText: 'Avisar com antecedência de',
            ),
            items: const [
              DropdownMenuItem(value: 1, child: Text('1 hora')),
              DropdownMenuItem(value: 24, child: Text('1 dia')),
              DropdownMenuItem(value: 72, child: Text('3 dias')),
            ],
            onChanged: _saving
                ? null
                : (value) => setState(() => _antecedencia = value!),
          ),
        ],
        const SizedBox(height: 24),
        FilledButton.icon(
          onPressed: _saving ? null : _save,
          icon: _saving
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.save_outlined),
          label: Text(_saving ? 'Salvando…' : 'Salvar preferências'),
        ),
        const SizedBox(height: 24),
        const SizedBox(height: 16),
        const AboutListTile(
          applicationName: 'Gestão Acadêmica',
          applicationVersion: '1.0.0',
          applicationIcon: AppLogo(size: 56),
          aboutBoxChildren: [
            Text(
              'Organização acadêmica para estudantes universitários, com dados armazenados no próprio dispositivo.',
            ),
          ],
          child: Text('Sobre o aplicativo'),
        ),
      ],
    ),
  );
}
