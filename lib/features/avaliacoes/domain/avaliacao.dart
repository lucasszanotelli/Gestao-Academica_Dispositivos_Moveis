import '../../../core/errors/app_exception.dart';
import '../../../core/utils/validation.dart';

enum TipoAvaliacao {
  prova('Prova'),
  trabalho('Trabalho avaliativo'),
  seminario('Seminário'),
  projeto('Projeto'),
  pratica('Avaliação prática'),
  outros('Outros');

  const TipoAvaliacao(this.label);
  final String label;
}

class Avaliacao {
  Avaliacao({
    this.id,
    required this.disciplinaId,
    required String titulo,
    this.tipo = TipoAvaliacao.prova,
    required this.dataAvaliacao,
    this.peso = 1,
    this.nota,
  }) : titulo = titulo.trim() {
    requireId(disciplinaId);
    requireName(this.titulo, 'o nome da avaliação');
    if (!peso.isFinite || peso <= 0) {
      throw const ValidationException('O peso deve ser maior que zero.');
    }
    if (nota != null) requireGrade(nota!, 'A nota');
  }

  final int? id;
  final int disciplinaId;
  final String titulo;
  final TipoAvaliacao tipo;
  final DateTime dataAvaliacao;
  final double peso;
  final double? nota;
}
