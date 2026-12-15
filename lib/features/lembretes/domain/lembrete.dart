class Lembrete {
  const Lembrete({
    required this.idRegistro,
    required this.avaliacao,
    required this.titulo,
    required this.disciplina,
    required this.compromisso,
    required this.antecedencia,
  });

  final int idRegistro;
  final bool avaliacao;
  final String titulo;
  final String disciplina;
  final DateTime compromisso;
  final Duration antecedencia;

  int get id => idRegistro * 2 + (avaliacao ? 1 : 0);
  DateTime get horario => compromisso.subtract(antecedencia);
}
