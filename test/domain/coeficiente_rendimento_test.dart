import 'package:flutter_test/flutter_test.dart';
import 'package:gestao_academica/features/perfil/domain/coeficiente_rendimento.dart';
import 'package:gestao_academica/features/disciplinas/domain/disciplina.dart';
import 'package:gestao_academica/features/avaliacoes/domain/avaliacao.dart';

void main() {
  test('CR pondera médias e inclui reprovação, excluindo notas incompletas e carga ausente', () {
    Disciplina disciplina(int id, int? carga) =>
        Disciplina(id: id, periodoId: id, nome: 'D$id', cargaHoraria: carga);
    Avaliacao nota(int id, double? nota, [double peso = 1]) => Avaliacao(
      disciplinaId: id,
      titulo: 'Prova',
      dataAvaliacao: DateTime(2026),
      nota: nota,
      peso: peso,
    );
    final cr = CoeficienteRendimento.calcular(
      [
        disciplina(1, 60),
        disciplina(2, 30),
        disciplina(3, 60),
        disciplina(4, null),
        disciplina(5, 60),
      ],
      {
        1: [nota(1, 6), nota(1, 10, 3)], // Média 9
        2: [nota(2, 3)],
        3: [nota(3, 10), nota(3, null)],
        4: [nota(4, 10)],
      },
    );
    expect(cr.media, closeTo(7, 0.0001));
    expect(cr.disciplinas, 2);
    expect(CoeficienteRendimento.calcular([], {}).media, isNull);
  });
}
