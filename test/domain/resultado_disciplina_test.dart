import 'package:flutter_test/flutter_test.dart';
import 'package:gestao_academica/features/avaliacoes/domain/avaliacao.dart';
import 'package:gestao_academica/features/avaliacoes/domain/resultado_disciplina.dart';

Avaliacao prova(double? nota, double peso) => Avaliacao(
  disciplinaId: 1,
  titulo: 'Prova',
  dataAvaliacao: DateTime(2026),
  peso: peso,
  nota: nota,
);
void main() {
  test('média ponderada considera os pesos e o mínimo da disciplina', () {
    final result = ResultadoDisciplina.calcular([prova(6, 1), prova(9, 2)], 8);
    expect(result.media, 8);
    expect(result.pesoTotal, 3);
    expect(result.pesoAvaliado, 3);
    expect(result.situacao, SituacaoDisciplina.aprovada);
    expect(
      ResultadoDisciplina.calcular([prova(6, 1), prova(9, 2)], 9).situacao,
      SituacaoDisciplina.reprovada,
    );
  });
  test(
    'nota ausente não entra na média parcial e impede resultado definitivo',
    () {
      final result = ResultadoDisciplina.calcular([
        prova(10, 2),
        prova(null, 8),
      ], 6);
      expect(result.media, 10);
      expect(result.pesoTotal, 10);
      expect(result.pesoAvaliado, 2);
      expect(result.situacao, SituacaoDisciplina.parcial);
    },
  );
  test('sem avaliações ou sem notas não há média nem aprovação', () {
    for (final items in [
      <Avaliacao>[],
      [prova(null, 2)],
    ]) {
      final result = ResultadoDisciplina.calcular(items, 0);
      expect(result.media, isNull);
      expect(result.pesoAvaliado, 0);
      expect(result.situacao, SituacaoDisciplina.semNotas);
    }
  });
  test('nota zero é avaliada e não tratada como ausente', () {
    final result = ResultadoDisciplina.calcular([prova(0, 2), prova(9, 1)], 6);
    expect(result.media, 3);
    expect(result.pesoAvaliado, 3);
    expect(result.situacao, SituacaoDisciplina.reprovada);
  });
  test(
    'limite exato aprova e resultado abaixo não arredonda para aprovação',
    () {
      expect(
        ResultadoDisciplina.calcular([prova(7, 1), prova(7, 2)], 7).situacao,
        SituacaoDisciplina.aprovada,
      );
      expect(
        ResultadoDisciplina.calcular([prova(5.999, 1)], 6).situacao,
        SituacaoDisciplina.reprovada,
      );
    },
  );
}
