import '../../../core/utils/validation.dart';
import 'avaliacao.dart';

enum SituacaoDisciplina { semNotas, parcial, aprovada, reprovada }

class ResultadoDisciplina {
  ResultadoDisciplina.calcular(List<Avaliacao> avaliacoes, double mediaMinima) {
    requireGrade(mediaMinima, 'A média mínima');
    pesoTotal = avaliacoes.fold(0, (total, a) => total + a.peso);
    final comNota = avaliacoes.where((a) => a.nota != null).toList();
    pesoAvaliado = comNota.fold(0, (total, a) => total + a.peso);
    final somaPonderada = comNota.fold<double>(
      0,
      (total, a) => total + a.nota! * a.peso,
    );
    media = pesoAvaliado == 0 ? null : somaPonderada / pesoAvaliado;
    situacao = comNota.isEmpty
        ? SituacaoDisciplina.semNotas
        : comNota.length != avaliacoes.length
        ? SituacaoDisciplina.parcial
        : media! >= mediaMinima
        ? SituacaoDisciplina.aprovada
        : SituacaoDisciplina.reprovada;
  }

  late final double pesoTotal;
  late final double pesoAvaliado;
  late final double? media;
  late final SituacaoDisciplina situacao;
}
