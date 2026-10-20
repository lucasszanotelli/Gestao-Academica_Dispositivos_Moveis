import '../../../core/errors/app_exception.dart';
import '../../../core/utils/validation.dart';

class PeriodoLetivo {
  PeriodoLetivo({
    this.id,
    required String nome,
    required DateTime dataInicio,
    required DateTime dataFim,
    this.ativo = false,
  }) : nome = nome.trim(),
       dataInicio = dateOnly(dataInicio),
       dataFim = dateOnly(dataFim) {
    requireName(this.nome, 'o nome do período');
    if (this.dataFim.isBefore(this.dataInicio)) {
      throw const ValidationException(
        'O término não pode ser anterior ao início.',
      );
    }
  }

  final int? id;
  final String nome;
  final DateTime dataInicio;
  final DateTime dataFim;
  final bool ativo;
}
