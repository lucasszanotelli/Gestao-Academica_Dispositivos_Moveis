import '../errors/app_exception.dart';

void requireName(String value, String field) {
  if (value.trim().isEmpty) {
    throw ValidationException('Informe $field.');
  }
}

void requireGrade(double value, String field) {
  if (!value.isFinite || value < 0 || value > 10) {
    throw ValidationException('$field deve estar entre 0 e 10.');
  }
}

void requireId(int value) {
  if (value <= 0) {
    throw const ValidationException('Selecione um registro existente.');
  }
}

// Períodos representam dias civis, sem conversão de fuso horário.
String encodeDate(DateTime date) =>
    '${date.year.toString().padLeft(4, '0')}-'
    '${date.month.toString().padLeft(2, '0')}-'
    '${date.day.toString().padLeft(2, '0')}';

DateTime dateOnly(DateTime date) => DateTime(date.year, date.month, date.day);
