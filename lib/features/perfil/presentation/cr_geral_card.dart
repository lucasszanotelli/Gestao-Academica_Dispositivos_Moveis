import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../app/providers.dart';
import '../../../core/widgets/async_content.dart';
import '../domain/coeficiente_rendimento.dart';

class CrGeralCard extends ConsumerStatefulWidget {
  const CrGeralCard({super.key, this.mostrarDetalhes = false});

  final bool mostrarDetalhes;

  @override
  ConsumerState<CrGeralCard> createState() => _CrGeralCardState();
}

class _CrGeralCardState extends ConsumerState<CrGeralCard> {
  bool _salvando = false;

  Future<void> _salvarEscala(EscalaCr selecionada) async {
    if (_salvando || selecionada == ref.read(escalaCrProvider).asData?.value) {
      return;
    }
    setState(() => _salvando = true);
    try {
      await ref.read(escalaCrProvider.notifier).salvar(selecionada);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Não foi possível salvar a escala do CR.'),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _salvando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context).textTheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: AsyncContent(
          value: ref.watch(escalaCrProvider),
          onRetry: () => ref.invalidate(escalaCrProvider),
          builder: (escala) => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(child: Text('CR geral', style: tema.titleLarge)),
                  PopupMenuButton<EscalaCr>(
                    tooltip: 'Configurar escala do CR',
                    icon: const Icon(Icons.settings_outlined),
                    enabled: !_salvando,
                    onSelected: _salvarEscala,
                    itemBuilder: (context) => [
                      for (final opcao in EscalaCr.values)
                        CheckedPopupMenuItem(
                          value: opcao,
                          checked: escala == opcao,
                          child: Text('0 a ${opcao.maximo}'),
                        ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 8),
              AsyncContent(
                value: ref.watch(crGeralProvider),
                onRetry: () => ref.invalidate(crGeralProvider),
                builder: (cr) {
                  final media = cr.media;
                  final numero = media == null
                      ? null
                      : NumberFormat(
                          '0.00',
                          'pt_BR',
                        ).format(escala.converter(media));
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        numero == null
                            ? 'Ainda sem CR'
                            : '$numero / ${escala.maximo}',
                        style: widget.mostrarDetalhes
                            ? tema.headlineMedium
                            : tema.headlineSmall,
                      ),
                      Text(
                        widget.mostrarDetalhes
                            ? '${cr.disciplinas} disciplina(s) no cálculo'
                            : 'Estimativa com ${cr.disciplinas} disciplina(s)',
                      ),
                    ],
                  );
                },
              ),
              if (widget.mostrarDetalhes) ...[
                const SizedBox(height: 12),
                const Text(
                  'Média das disciplinas ponderada pela carga horária, em todos os períodos. Inclui aprovações e reprovações com todas as notas preenchidas. Disciplinas sem carga horária não entram no cálculo.',
                ),
                const SizedBox(height: 8),
                const Text(
                  'Estimativa com base nas avaliações cadastradas. O CR oficial pode seguir regras diferentes na sua instituição.',
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
