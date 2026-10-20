import '../../../core/errors/app_exception.dart';
import '../../../core/utils/validation.dart';

enum TipoAtividade {
  trabalho('Trabalho'),
  exercicio('Exercício'),
  projeto('Projeto'),
  leitura('Leitura'),
  seminario('Seminário'),
  outra('Outra atividade');

  const TipoAtividade(this.label);
  final String label;
}

enum Prioridade {
  baixa('Baixa'),
  media('Média'),
  alta('Alta');

  const Prioridade(this.label);
  final String label;
}

class Atividade {
  Atividade({
    this.id,
    required this.disciplinaId,
    required String titulo,
    this.descricao = '',
    this.tipo = TipoAtividade.trabalho,
    required this.dataEntrega,
    this.prioridade = Prioridade.media,
    this.concluida = false,
    this.dataConclusao,
  }) : titulo = titulo.trim() {
    requireId(disciplinaId);
    requireName(this.titulo, 'o título da atividade');
    if (concluida != (dataConclusao != null)) {
      throw const ValidationException(
        'Confira a situação e a data de conclusão.',
      );
    }
  }

  final int? id;
  final int disciplinaId;
  final String titulo;
  final String descricao;
  final TipoAtividade tipo;
  final DateTime dataEntrega;
  final Prioridade prioridade;
  final bool concluida;
  final DateTime? dataConclusao;

  bool atrasadaEm(DateTime agora) => !concluida && dataEntrega.isBefore(agora);

  Atividade comConclusao(DateTime? instante) => Atividade(
    id: id,
    disciplinaId: disciplinaId,
    titulo: titulo,
    descricao: descricao,
    tipo: tipo,
    dataEntrega: dataEntrega,
    prioridade: prioridade,
    concluida: instante != null,
    dataConclusao: instante,
  );
}
