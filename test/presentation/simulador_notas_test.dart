import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gestao_academica/features/avaliacoes/domain/avaliacao.dart';
import 'package:gestao_academica/features/avaliacoes/presentation/simulador_notas_dialog.dart';

void main() {
  testWidgets('mostra a nota necessária e recalcula com a hipótese digitada', (
    tester,
  ) async {
    final avaliacoes = [
      Avaliacao(
        disciplinaId: 1,
        titulo: 'Primeira prova',
        dataAvaliacao: DateTime(2026, 11),
        peso: 4,
        nota: 8,
      ),
      Avaliacao(
        disciplinaId: 1,
        titulo: 'Segunda prova',
        dataAvaliacao: DateTime(2026, 12),
        peso: 6,
      ),
    ];

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SimuladorNotasDialog(avaliacoes: avaliacoes, mediaMinima: 6),
        ),
      ),
    );
    expect(
      find.text('Você precisa tirar 4,67 na avaliação restante.'),
      findsOneWidget,
    );

    await tester.enterText(find.byType(TextField), '11');
    await tester.pump();
    expect(find.text('Informe uma nota entre 0 e 10.'), findsOneWidget);

    await tester.enterText(find.byType(TextField), '4,67');
    await tester.pump();
    expect(
      find.text('Média projetada: 6. Atingiria a média mínima.'),
      findsOneWidget,
    );
    expect(avaliacoes.last.nota, isNull);
  });
}
