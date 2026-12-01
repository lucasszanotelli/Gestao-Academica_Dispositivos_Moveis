import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../data/auth_controller.dart';
import '../../../core/widgets/app_logo.dart';

class AuthPage extends ConsumerStatefulWidget {
  const AuthPage({super.key, this.cadastro = false});
  final bool cadastro;

  @override
  ConsumerState<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends ConsumerState<AuthPage> {
  final _form = GlobalKey<FormState>();
  final _nome = TextEditingController();
  final _email = TextEditingController();
  final _nascimento = TextEditingController();
  final _senha = TextEditingController();
  final _confirmacao = TextEditingController();
  bool _mostrarSenha = false;
  bool _mostrarConfirmacao = false;

  @override
  void dispose() {
    for (final controller in [
      _nome,
      _email,
      _nascimento,
      _senha,
      _confirmacao,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _enviar() async {
    if (ref.read(authProvider).ocupado || !_form.currentState!.validate()) {
      return;
    }
    FocusScope.of(context).unfocus();
    final controller = ref.read(authProvider.notifier);
    if (widget.cadastro) {
      await controller.cadastrar(
        nome: _nome.text,
        email: _email.text.trim(),
        senha: _senha.text,
        nascimento: DateFormat('dd/MM/yyyy')
            .parseStrict(_nascimento.text.trim()),
      );
    } else {
      await controller.entrarComEmail(_email.text.trim(), _senha.text);
    }
  }

  void _alternarTela() {
    ref.read(authProvider.notifier).limparErro();
    context.go(widget.cadastro ? '/login' : '/cadastro');
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(authProvider);
    final busy = session.ocupado;
    final theme = Theme.of(context);
    return PopScope(
      canPop: !busy,
      child: Scaffold(
        appBar: widget.cadastro
            ? AppBar(
                title: const Text('Criar conta'),
                leading: IconButton(
                  tooltip: 'Voltar ao login',
                  onPressed: busy ? null : _alternarTela,
                  icon: const Icon(Icons.arrow_back),
                ),
              )
            : null,
        body: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) => SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: (constraints.maxHeight - 48).clamp(
                    0,
                    double.infinity,
                  ),
                ),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 460),
                    child: AutofillGroup(
                      child: Form(
                        key: _form,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const Center(child: AppLogo(size: 136)),
                            const SizedBox(height: 16),
                            Text(
                              'Gestão Acadêmica',
                              textAlign: TextAlign.center,
                              style: theme.textTheme.headlineSmall,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              widget.cadastro
                                  ? 'Crie sua conta para começar'
                                  : 'Entre para organizar seus estudos',
                              textAlign: TextAlign.center,
                              style: theme.textTheme.bodyLarge,
                            ),
                            const SizedBox(height: 32),
                            if (widget.cadastro) ...[
                              TextFormField(
                                controller: _nome,
                                enabled: !busy,
                                maxLength: 80,
                                textCapitalization: TextCapitalization.words,
                                autofillHints: const [AutofillHints.name],
                                textInputAction: TextInputAction.next,
                                decoration: const InputDecoration(
                                  labelText: 'Nome',
                                  prefixIcon: Icon(Icons.person_outline),
                                ),
                                validator: (value) =>
                                    value == null || value.trim().isEmpty
                                    ? 'Informe seu nome.'
                                    : null,
                              ),
                              const SizedBox(height: 16),
                              TextFormField(
                                controller: _nascimento,
                                enabled: !busy,
                                keyboardType: TextInputType.datetime,
                                textInputAction: TextInputAction.next,
                                decoration: const InputDecoration(
                                  labelText: 'Data de nascimento',
                                  hintText: 'dd/mm/aaaa',
                                  prefixIcon: Icon(Icons.cake_outlined),
                                ),
                                validator: (value) {
                                  try {
                                    final date = DateFormat('dd/MM/yyyy')
                                        .parseStrict(value?.trim() ?? '');
                                    if (date.year < 1900 ||
                                        date.isAfter(DateTime.now())) {
                                      return 'Informe uma data entre 1900 e hoje.';
                                    }
                                  } catch (_) {
                                    return 'Informe uma data válida: dd/mm/aaaa.';
                                  }
                                  return null;
                                },
                              ),
                              const SizedBox(height: 16),
                            ],
                            TextFormField(
                              controller: _email,
                              enabled: !busy,
                              keyboardType: TextInputType.emailAddress,
                              autofillHints: const [AutofillHints.email],
                              autocorrect: false,
                              textInputAction: TextInputAction.next,
                              decoration: const InputDecoration(
                                labelText: 'E-mail',
                                prefixIcon: Icon(Icons.mail_outline),
                              ),
                              validator: (value) =>
                                  RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$')
                                      .hasMatch(value?.trim() ?? '')
                                  ? null
                                  : 'Informe um e-mail válido.',
                            ),
                            const SizedBox(height: 16),
                            TextFormField(
                              controller: _senha,
                              enabled: !busy,
                              obscureText: !_mostrarSenha,
                              autocorrect: false,
                              enableSuggestions: false,
                              autofillHints: [
                                widget.cadastro
                                    ? AutofillHints.newPassword
                                    : AutofillHints.password,
                              ],
                              textInputAction: widget.cadastro
                                  ? TextInputAction.next
                                  : TextInputAction.done,
                              onFieldSubmitted: (_) {
                                if (!widget.cadastro) _enviar();
                              },
                              decoration: InputDecoration(
                                labelText: 'Senha',
                                prefixIcon: const Icon(Icons.lock_outline),
                                suffixIcon: IconButton(
                                  tooltip: _mostrarSenha
                                      ? 'Ocultar senha'
                                      : 'Mostrar senha',
                                  onPressed: busy
                                      ? null
                                      : () => setState(
                                          () => _mostrarSenha = !_mostrarSenha,
                                        ),
                                  icon: Icon(
                                    _mostrarSenha
                                        ? Icons.visibility_off_outlined
                                        : Icons.visibility_outlined,
                                  ),
                                ),
                              ),
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Informe sua senha.';
                                }
                                if (widget.cadastro && value.length < 6) {
                                  return 'Use pelo menos 6 caracteres.';
                                }
                                return null;
                              },
                            ),
                            if (widget.cadastro) ...[
                              const SizedBox(height: 16),
                              TextFormField(
                                controller: _confirmacao,
                                enabled: !busy,
                                obscureText: !_mostrarConfirmacao,
                                autocorrect: false,
                                enableSuggestions: false,
                                textInputAction: TextInputAction.done,
                                onFieldSubmitted: (_) => _enviar(),
                                decoration: InputDecoration(
                                  labelText: 'Confirmar senha',
                                  prefixIcon: const Icon(Icons.lock_outline),
                                  suffixIcon: IconButton(
                                    tooltip: _mostrarConfirmacao
                                        ? 'Ocultar confirmação'
                                        : 'Mostrar confirmação',
                                    onPressed: busy
                                        ? null
                                        : () => setState(
                                            () => _mostrarConfirmacao =
                                                !_mostrarConfirmacao,
                                          ),
                                    icon: Icon(
                                      _mostrarConfirmacao
                                          ? Icons.visibility_off_outlined
                                          : Icons.visibility_outlined,
                                    ),
                                  ),
                                ),
                                validator: (value) =>
                                    value == null || value.isEmpty
                                    ? 'Confirme sua senha.'
                                    : value != _senha.text
                                    ? 'As senhas não coincidem.'
                                    : null,
                              ),
                            ],
                            if (session.erro != null) ...[
                              const SizedBox(height: 16),
                              Semantics(
                                liveRegion: true,
                                child: Text(
                                  session.erro!,
                                  style: TextStyle(
                                    color: theme.colorScheme.error,
                                  ),
                                ),
                              ),
                            ],
                            const SizedBox(height: 24),
                            FilledButton(
                              onPressed: busy ? null : _enviar,
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 12,
                                ),
                                child: busy
                                    ? const SizedBox(
                                        width: 20,
                                        height: 20,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                        ),
                                      )
                                    : Text(
                                        widget.cadastro
                                            ? 'Cadastrar'
                                            : 'Entrar',
                                      ),
                              ),
                            ),
                            const SizedBox(height: 12),
                            OutlinedButton.icon(
                              onPressed: busy
                                  ? null
                                  : () => ref
                                        .read(authProvider.notifier)
                                        .entrar(),
                              icon: const Text(
                                'G',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 20,
                                ),
                              ),
                              label: const Padding(
                                padding: EdgeInsets.symmetric(vertical: 12),
                                child: Text('Entrar com Google'),
                              ),
                            ),
                            const SizedBox(height: 16),
                            TextButton(
                              onPressed: busy ? null : _alternarTela,
                              child: Text(
                                widget.cadastro
                                    ? 'Já tenho conta. Entrar'
                                    : 'Não tenho conta. Cadastrar',
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
