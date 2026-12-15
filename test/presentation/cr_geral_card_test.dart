import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gestao_academica/app/providers.dart';
import 'package:gestao_academica/features/configuracoes/data/configuracao_repository.dart';
import 'package:gestao_academica/features/perfil/domain/coeficiente_rendimento.dart';
import 'package:gestao_academica/features/perfil/presentation/cr_geral_card.dart';

class _Preferencias extends Fake implements ConfiguracaoRepository {
  EscalaCr escala = EscalaCr.dez;

  @override
  Future<EscalaCr> carregarEscalaCr() async => escala;

  @override
  Future<void> salvarEscalaCr(EscalaCr value) async => escala = value;
}

void main() {
  testWidgets('a mesma escala é aplicada aos cartões de Início e Perfil', (
    tester,
  ) async {
    final preferencias = _Preferencias();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          configuracaoRepositoryProvider.overrideWithValue(preferencias),
          crGeralProvider.overrideWith(
            (ref) async =>
                const CoeficienteRendimento(media: 8.123, disciplinas: 3),
          ),
        ],
        child: const MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: Column(
                children: [CrGeralCard(), CrGeralCard(mostrarDetalhes: true)],
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('8,12 / 10'), findsNWidgets(2));

    final botoes = find.byTooltip('Configurar escala do CR');
    await tester.tap(botoes.first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('0 a 100'));
    await tester.pumpAndSettle();
    expect(preferencias.escala, EscalaCr.cem);
    expect(find.text('81,23 / 100'), findsNWidgets(2));

    await tester.tap(botoes.last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('0 a 10'));
    await tester.pumpAndSettle();
    expect(preferencias.escala, EscalaCr.dez);
    expect(find.text('8,12 / 10'), findsNWidgets(2));
  });
}
