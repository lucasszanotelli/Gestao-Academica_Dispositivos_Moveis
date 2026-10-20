import '../../../core/errors/app_exception.dart';
import '../../../core/utils/validation.dart';

class Disciplina {
  Disciplina({
    this.id,
    required this.periodoId,
    required String nome,
    String? professor,
    this.cargaHoraria,
    this.cor = 0xFF3949AB,
    this.mediaMinima = 6,
  }) : nome = nome.trim(),
       professor = professor?.trim() {
    requireName(this.nome, 'o nome da disciplina');
    requireId(periodoId);
    requireGrade(mediaMinima, 'A média mínima');
    if (cargaHoraria != null && cargaHoraria! <= 0) {
      throw const ValidationException('A carga horária deve ser positiva.');
    }
  }

  final int? id;
  final int periodoId;
  final String nome;
  final String? professor;
  final int? cargaHoraria;
  final int cor;
  final double mediaMinima;
}
