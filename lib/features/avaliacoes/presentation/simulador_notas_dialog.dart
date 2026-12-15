import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/widgets/academic_forms.dart';
import '../domain/avaliacao.dart';
import '../domain/simulacao_notas.dart';

class SimuladorNotasDialog extends StatefulWidget {
  const SimuladorNotasDialog({
    super.key,
    required this.avaliacoes,
    required this.mediaMinima,
  });

  final List<Avaliacao> avaliacoes;
  final double mediaMinima;

  @override
  State<SimuladorNotasDialog> createState() => _SimuladorNotasDialogState();
}

class _SimuladorNotasDialogState extends State<SimuladorNotasDialog> {
  final _entradas = <Avaliacao, String>{};
  final _formato = NumberFormat('0.##', 'pt_BR');

  static bool _notaValida(double? nota) =>
      nota != null && nota.isFinite && nota >= 0 && nota <= 10;

  @override
  Widget build(BuildContext context) {
    final pendentes = widget.avaliacoes.where((a) => a.nota == null).toList();
    final simuladas = <Avaliacao, double>{};
    var invalida = false;
    for (final avaliacao in pendentes) {
      final entrada = _entradas[avaliacao]?.trim() ?? '';
      if (entrada.isEmpty) continue;
      final nota = parseDecimal(entrada);
      if (_notaValida(nota)) {
        simuladas[avaliacao] = nota!;
      } else {
        invalida = true;
      }
    }
    final simulacao = simularNotas(
      widget.avaliacoes,
      widget.mediaMinima,
      notasSimuladas: simuladas,
    );
    return AlertDialog(
      title: const Text('Simulador de notas'),
      scrollable: true,
      content: SizedBox(
        width: 400,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Média mínima: ${_formato.format(widget.mediaMinima)}'),
            const SizedBox(height: 12),
            if (pendentes.isEmpty)
              const Text(
                'Cadastre uma avaliação com peso e deixe a nota em branco para simular.',
              )
            else ...[
              const Text(
                'Digite notas hipotéticas ou deixe os campos em branco para descobrir quanto precisa tirar.',
              ),
              for (final avaliacao in pendentes)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: TextField(
                    key: ObjectKey(avaliacao),
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    onChanged: (value) =>
                        setState(() => _entradas[avaliacao] = value),
                    decoration: InputDecoration(
                      labelText: avaliacao.titulo,
                      helperText: 'Peso ${_formato.format(avaliacao.peso)}',
                      errorText:
                          (_entradas[avaliacao]?.trim().isNotEmpty ?? false) &&
                              !_notaValida(parseDecimal(_entradas[avaliacao]!))
                          ? 'Informe uma nota entre 0 e 10.'
                          : null,
                    ),
                  ),
                ),
              const SizedBox(height: 16),
              if (!invalida)
                Semantics(
                  liveRegion: true,
                  child: Text(
                    _resultado(simulacao),
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
              const SizedBox(height: 8),
              const Text('As notas simuladas são descartadas ao fechar.'),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Fechar'),
        ),
      ],
    );
  }

  String _resultado(SimulacaoNotas simulacao) {
    final necessaria = simulacao.notaNecessaria;
    if (necessaria == null) {
      final media = simulacao.mediaProjetada!;
      final situacao = media >= widget.mediaMinima
          ? 'Atingiria a média mínima.'
          : 'Ficaria abaixo da média mínima.';
      return 'Média projetada: ${_formato.format(media)}. $situacao';
    }
    if (necessaria > 10 + 1e-9) {
      return 'Com este cenário, a média mínima fica fora do alcance mesmo com nota 10 nas avaliações restantes.';
    }
    if (necessaria < 1e-9) {
      return 'A média mínima já seria atingida mesmo com zero nas avaliações restantes.';
    }
    final arredondada = ((necessaria * 100) - 1e-8).ceil() / 100;
    return simulacao.avaliacoesRestantes > 1
        ? 'Você precisa de média ponderada de ${_formato.format(arredondada)} nas avaliações restantes.'
        : 'Você precisa tirar ${_formato.format(arredondada)} na avaliação restante.';
  }
}
