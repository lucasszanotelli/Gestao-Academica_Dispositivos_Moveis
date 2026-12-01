import '../../../core/errors/app_exception.dart';

enum TemaApp { automatico, claro, escuro }

class Configuracao {
  Configuracao({
    String nomeUsuario = '',
    this.dataNascimento,
    String instituicao = '',
    this.tema = TemaApp.automatico,
    this.notificacoesAtivas = false,
    this.antecedenciaLembrete = 24,
  }) : nomeUsuario = nomeUsuario.trim(),
       instituicao = instituicao.trim() {
    if (dataNascimento != null && dataNascimento!.isAfter(DateTime.now())) {
      throw const ValidationException(
        'A data de nascimento não pode ser futura.',
      );
    }
    if (![1, 24, 72].contains(antecedenciaLembrete)) {
      throw const ValidationException('Escolha 1 hora, 1 dia ou 3 dias.');
    }
  }

  final String nomeUsuario;
  final DateTime? dataNascimento;
  final String instituicao;
  final TemaApp tema;
  final bool notificacoesAtivas;
  // Horas; não confundir com minutos ao integrar notificações na Fase 4.
  final int antecedenciaLembrete;
}
