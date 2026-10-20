import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../domain/avaliacao.dart';
import '../domain/resultado_disciplina.dart';

class ResultadoCard extends StatelessWidget {
  const ResultadoCard({
    super.key,
    required this.avaliacoes,
    required this.mediaMinima,
  });
  final List<Avaliacao> avaliacoes;
  final double mediaMinima;
  @override
  Widget build(BuildContext context) {
    final result = ResultadoDisciplina.calcular(avaliacoes, mediaMinima);
    final number = NumberFormat('0.##', 'pt_BR');
    final label = switch (result.situacao) {
      SituacaoDisciplina.semNotas => 'Sem notas registradas',
      SituacaoDisciplina.parcial => 'Média parcial',
      SituacaoDisciplina.aprovada => 'Média final • Aprovada',
      SituacaoDisciplina.reprovada => 'Média final • Reprovada',
    };
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            Text(
              result.media == null
                  ? 'Média: —'
                  : 'Média: ${number.format(result.media)} / 10',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            Text('Média mínima: ${number.format(mediaMinima)}'),
            const Text('A comparação utiliza a média sem arredondamento.'),
            Text(
              'Peso avaliado: ${number.format(result.pesoAvaliado)} / Peso total previsto: ${number.format(result.pesoTotal)}',
            ),
            if (result.situacao == SituacaoDisciplina.parcial ||
                result.situacao == SituacaoDisciplina.semNotas)
              const Padding(
                padding: EdgeInsets.only(top: 12),
                child: Text(
                  'A média parcial não representa necessariamente a média final. O resultado só será definitivo quando todas as avaliações cadastradas tiverem nota.',
                ),
              ),
          ],
        ),
      ),
    );
  }
}
