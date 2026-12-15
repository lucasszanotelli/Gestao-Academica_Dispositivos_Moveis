import '../../avaliacoes/domain/avaliacao.dart';
import '../../avaliacoes/domain/resultado_disciplina.dart';
import '../../disciplinas/domain/disciplina.dart';

enum EscalaCr {
  dez(10),
  cem(100);

  const EscalaCr(this.maximo);
  final int maximo;

  double converter(double media) => media * (maximo / 10);
}

class CoeficienteRendimento {
  const CoeficienteRendimento({this.media, this.disciplinas = 0});
  final double? media;
  final int disciplinas;

  static CoeficienteRendimento calcular(
    List<Disciplina> disciplinas,
    Map<int, List<Avaliacao>> avaliacoes,
  ) {
    double soma = 0;
    int horas = 0;
    int quantidade = 0;
    for (final disciplina in disciplinas) {
      final carga = disciplina.cargaHoraria;
      final resultado = ResultadoDisciplina.calcular(
        avaliacoes[disciplina.id] ?? [],
        disciplina.mediaMinima,
      );
      if (carga == null ||
          resultado.media == null ||
          resultado.situacao == SituacaoDisciplina.parcial) {
        continue;
      }
      soma += resultado.media! * carga;
      horas += carga;
      quantidade++;
    }
    return CoeficienteRendimento(
      media: horas == 0 ? null : soma / horas,
      disciplinas: quantidade,
    );
  }
}
