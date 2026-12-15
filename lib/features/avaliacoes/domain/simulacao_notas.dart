import '../../../core/utils/validation.dart';
import 'avaliacao.dart';

typedef SimulacaoNotas = ({
  double? mediaProjetada,
  double? notaNecessaria,
  int avaliacoesRestantes,
});

SimulacaoNotas simularNotas(
  List<Avaliacao> avaliacoes,
  double mediaMinima, {
  Map<Avaliacao, double> notasSimuladas = const {},
}) {
  requireGrade(mediaMinima, 'A média mínima');
  var pesoTotal = 0.0;
  var pesoRestante = 0.0;
  var avaliacoesRestantes = 0;
  var pontos = 0.0;
  for (final avaliacao in avaliacoes) {
    final nota = avaliacao.nota ?? notasSimuladas[avaliacao];
    pesoTotal += avaliacao.peso;
    if (nota == null) {
      avaliacoesRestantes++;
      pesoRestante += avaliacao.peso;
    } else {
      requireGrade(nota, 'A nota');
      pontos += nota * avaliacao.peso;
    }
  }

  if (pesoRestante == 0) {
    return (
      mediaProjetada: pesoTotal == 0 ? null : pontos / pesoTotal,
      notaNecessaria: null,
      avaliacoesRestantes: 0,
    );
  }

  final necessario = (mediaMinima * pesoTotal - pontos) / pesoRestante;
  return (
    mediaProjetada: null,
    notaNecessaria: necessario < 0 ? 0 : necessario,
    avaliacoesRestantes: avaliacoesRestantes,
  );
}
