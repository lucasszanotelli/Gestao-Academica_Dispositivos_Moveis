import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../app/providers.dart';
import '../../../core/widgets/async_content.dart';
import '../../auth/data/auth_controller.dart';
import '../../auth/presentation/conta_google_card.dart';
import '../../configuracoes/domain/configuracao.dart';

class PerfilPage extends ConsumerWidget {
  const PerfilPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authProvider).usuario;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text('Meu perfil', style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: 16),
        const ContaGoogleCard(),
        const SizedBox(height: 16),
        AsyncContent(
          value: ref.watch(configuracaoProvider),
          onRetry: () => ref.invalidate(configuracaoProvider),
          builder: (settings) => _PerfilForm(
            key: ObjectKey(settings),
            settings: settings,
            nomeGoogle: user?.displayName,
          ),
        ),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('CR geral', style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 12),
                AsyncContent(
                  value: ref.watch(crGeralProvider),
                  onRetry: () => ref.invalidate(crGeralProvider),
                  builder: (cr) => Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        cr.media == null
                            ? 'Ainda sem CR'
                            : '${NumberFormat('0.00', 'pt_BR').format(cr.media)} / 10',
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                      Text('${cr.disciplinas} disciplina(s) no cálculo'),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Média das disciplinas ponderada pela carga horária, em todos os períodos. Inclui aprovações e reprovações com todas as notas preenchidas. Disciplinas sem carga horária não entram no cálculo.',
                ),
                const SizedBox(height: 8),
                const Text(
                  'Estimativa com base nas avaliações cadastradas. O CR oficial pode seguir regras diferentes na sua instituição.',
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _PerfilForm extends ConsumerStatefulWidget {
  const _PerfilForm({super.key, required this.settings, this.nomeGoogle});
  final Configuracao settings;
  final String? nomeGoogle;

  @override
  ConsumerState<_PerfilForm> createState() => _PerfilFormState();
}

class _PerfilFormState extends ConsumerState<_PerfilForm> {
  final _form = GlobalKey<FormState>();
  late final _nome = TextEditingController(
    text: widget.settings.nomeUsuario.isEmpty
        ? widget.nomeGoogle ?? ''
        : widget.settings.nomeUsuario,
  );
  late final _instituicao = TextEditingController(
    text: widget.settings.instituicao,
  );
  late final _nascimento = TextEditingController(
    text: widget.settings.dataNascimento == null
        ? ''
        : DateFormat('dd/MM/yyyy').format(widget.settings.dataNascimento!),
  );
  bool _saving = false;

  @override
  void dispose() {
    _nome.dispose();
    _instituicao.dispose();
    _nascimento.dispose();
    super.dispose();
  }

  Future<void> _selecionarNascimento() async {
    if (_saving) return;
    final hoje = DateUtils.dateOnly(DateTime.now());
    final primeiraData = DateTime(1900);
    DateTime? atual;
    try {
      atual = DateFormat('dd/MM/yyyy').parseStrict(_nascimento.text);
    } catch (_) {
      // Um campo vazio começa no mês atual.
    }
    final inicial =
        atual == null || atual.isAfter(hoje) || atual.isBefore(primeiraData)
        ? hoje
        : atual;
    final selecionada = await showDatePicker(
      context: context,
      initialDate: inicial,
      firstDate: primeiraData,
      lastDate: hoje,
      initialEntryMode: DatePickerEntryMode.calendarOnly,
      helpText: 'Data de nascimento',
      cancelText: 'Cancelar',
      confirmText: 'Selecionar',
    );
    if (!mounted || selecionada == null) return;
    setState(
      () => _nascimento.text = DateFormat('dd/MM/yyyy').format(selecionada),
    );
  }

  Future<void> _salvar() async {
    if (_saving || !_form.currentState!.validate()) return;
    final settings = widget.settings;
    final value = Configuracao(
      nomeUsuario: _nome.text,
      instituicao: _instituicao.text,
      dataNascimento: _nascimento.text.trim().isEmpty
          ? null
          : DateFormat('dd/MM/yyyy').parseStrict(_nascimento.text.trim()),
      tema: settings.tema,
      notificacoesAtivas: settings.notificacoesAtivas,
      antecedenciaLembrete: settings.antecedenciaLembrete,
    );
    setState(() => _saving = true);
    try {
      await ref.read(configuracaoProvider.notifier).salvar(value);
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Perfil salvo.')));
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Não foi possível salvar o perfil. Tente novamente.'),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(20),
      child: Form(
        key: _form,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Dados pessoais',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _nome,
              enabled: !_saving,
              textCapitalization: TextCapitalization.words,
              maxLength: 80,
              decoration: const InputDecoration(labelText: 'Nome'),
              validator: (value) => value == null || value.trim().isEmpty
                  ? 'Informe seu nome.'
                  : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _nascimento,
              enabled: !_saving,
              readOnly: true,
              onTap: _selecionarNascimento,
              decoration: InputDecoration(
                labelText: 'Data de nascimento',
                hintText: 'Selecione no calendário',
                suffixIcon: IconButton(
                  tooltip: 'Selecionar data de nascimento',
                  onPressed: _saving ? null : _selecionarNascimento,
                  icon: const Icon(Icons.calendar_month_outlined),
                ),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) return null;
                try {
                  final date = DateFormat('dd/MM/yyyy')
                      .parseStrict(value.trim());
                  if (date.isAfter(DateTime.now()) || date.year < 1900) {
                    return 'Informe uma data entre 1900 e hoje.';
                  }
                } catch (_) {
                  return 'Use uma data válida no formato dd/mm/aaaa.';
                }
                return null;
              },
            ),
            const SizedBox(height: 20),
            TextFormField(
              controller: _instituicao,
              enabled: !_saving,
              textCapitalization: TextCapitalization.words,
              maxLength: 160,
              decoration: const InputDecoration(
                labelText: 'Escola ou faculdade',
              ),
            ),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: _saving ? null : _salvar,
              icon: const Icon(Icons.save_outlined),
              label: Text(_saving ? 'Salvando…' : 'Salvar perfil'),
            ),
            const SizedBox(height: 8),
            const Text(
              'Nome, nascimento e instituição ficam salvos neste dispositivo, separados por conta.',
            ),
          ],
        ),
      ),
    ),
  );
}
