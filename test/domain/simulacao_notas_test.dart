import 'package:flutter_test/flutter_test.dart';
import 'package:gestao_academica/features/avaliacoes/domain/avaliacao.dart';
import 'package:gestao_academica/features/avaliacoes/domain/simulacao_notas.dart';

Avaliacao prova(double? nota, double peso) => Avaliacao(
  disciplinaId: 1,
  titulo: 'Prova',
  dataAvaliacao: DateTime(2026),
  peso: peso,
  nota: nota,
);

void main() {
  test('calcula a nota necessária a partir dos pesos cadastrados', () {
    final resultado = simularNotas([prova(8, 4), prova(null, 6)], 6);
    expect(resultado.notaNecessaria, closeTo(4.6666667, 0.000001));
    expect(resultado.avaliacoesRestantes, 1);
    expect(resultado.mediaProjetada, isNull);
  });

  test('projeta a média sem alterar as notas registradas', () {
    final primeira = prova(8, 4);
    final segunda = prova(null, 6);
    final resultado = simularNotas(
      [primeira, segunda],
      6,
      notasSimuladas: {primeira: 0, segunda: 5},
    );
    expect(resultado.mediaProjetada, 6.2);
    expect(resultado.notaNecessaria, isNull);
    expect(segunda.nota, isNull);
    expect(primeira.nota, 8);
  });

  test('distingue meta garantida, meta inalcançável e série vazia', () {
    expect(simularNotas([prova(10, 9), prova(null, 1)], 6).notaNecessaria, 0);
    expect(simularNotas([prova(0, 9), prova(null, 1)], 6).notaNecessaria, 60);
    expect(simularNotas([], 6).mediaProjetada, isNull);
  });
}
