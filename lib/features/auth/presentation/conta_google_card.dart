import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/auth_controller.dart';

class ContaGoogleCard extends ConsumerWidget {
  const ContaGoogleCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(authProvider);
    final user = session.usuario;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.account_circle_outlined),
              title: Text(user?.displayName ?? 'Sua conta'),
              subtitle: Text(
                user?.email ??
                    'Entre com Google para salvar seu perfil no Firebase.',
              ),
            ),
            Text(
              user == null
                  ? 'Os dados sem login ficam separados dos dados de cada conta.'
                  : 'Seu perfil é salvo no Firebase. Disciplinas, notas e atividades ficam neste dispositivo.',
            ),
            if (session.erro != null) ...[
              const SizedBox(height: 8),
              Text(
                session.erro!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ],
            if (user != null && session.erro != null)
              TextButton(
                onPressed: session.ocupado
                    ? null
                    : () => ref.read(authProvider.notifier).salvarPerfil(),
                child: const Text('Salvar perfil novamente'),
              ),
            const SizedBox(height: 12),
            FilledButton.tonalIcon(
              onPressed: session.ocupado
                  ? null
                  : () {
                      final controller = ref.read(authProvider.notifier);
                      user == null ? controller.entrar() : controller.sair();
                    },
              icon: session.ocupado
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Icon(user == null ? Icons.login : Icons.logout),
              label: Text(
                session.ocupado
                    ? 'Aguarde…'
                    : user == null
                    ? 'Entrar com Google'
                    : 'Sair da conta',
              ),
            ),
          ],
        ),
      ),
    );
  }
}
