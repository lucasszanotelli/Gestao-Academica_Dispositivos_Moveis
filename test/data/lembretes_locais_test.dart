import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gestao_academica/features/lembretes/data/lembretes_locais.dart';
import 'package:gestao_academica/features/lembretes/domain/lembrete.dart';
import 'package:intl/date_symbol_data_local.dart';

void main() {
  final binding = TestWidgetsFlutterBinding.ensureInitialized();
  const canal = MethodChannel('dexterous.com/flutter/local_notifications');
  late Map<int, Map<dynamic, dynamic>> pendentes;
  late bool permitido;
  late int agendamentos;
  late LembretesLocais servico;

  setUp(() async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    await initializeDateFormatting('pt_BR');
    pendentes = {};
    permitido = true;
    agendamentos = 0;
    AndroidFlutterLocalNotificationsPlugin.registerWith();
    servico = LembretesLocais(plataforma: TargetPlatform.android);
    binding.defaultBinaryMessenger.setMockMethodCallHandler(canal, (
      chamada,
    ) async {
      switch (chamada.method) {
        case 'initialize':
          return true;
        case 'areNotificationsEnabled':
        case 'requestNotificationsPermission':
          return permitido;
        case 'pendingNotificationRequests':
          return pendentes.values.toList();
        case 'zonedSchedule':
          final dados = chamada.arguments as Map;
          pendentes[dados['id'] as int] = dados;
          agendamentos++;
          return null;
        case 'cancel':
          pendentes.remove((chamada.arguments as Map)['id']);
          return null;
        case 'cancelAll':
          pendentes.clear();
          return null;
      }
      throw UnsupportedError(chamada.method);
    });
  });
  tearDown(() {
    binding.defaultBinaryMessenger.setMockMethodCallHandler(canal, null);
    debugDefaultTargetPlatformOverride = null;
  });

  Lembrete evento(DateTime data, {bool avaliacao = false}) => Lembrete(
    idRegistro: 1,
    avaliacao: avaliacao,
    titulo: 'Programação',
    disciplina: 'POO',
    compromisso: data,
    antecedencia: const Duration(hours: 1),
  );

  test(
    'reagenda, cancela e distingue atividade e avaliação pelo tipo',
    () async {
      final amanha = DateTime.now().add(const Duration(days: 1));
      final entrega = evento(amanha);
      final prova = evento(amanha, avaliacao: true);
      final vencido = evento(DateTime.now());
      await servico.sincronizar('conta', [entrega, prova, vencido]);
      expect(pendentes.keys, unorderedEquals([entrega.id, prova.id]));
      expect(agendamentos, 2);

      await servico.sincronizar('conta', [entrega, prova]);
      expect(agendamentos, 2);

      final reagendada = evento(amanha.add(const Duration(days: 1)));
      await servico.sincronizar('conta', [reagendada]);
      expect(pendentes.keys, [entrega.id]);
      expect(agendamentos, 3);

      await servico.sincronizar(null, []);
      expect(pendentes, isEmpty);
    },
  );

  test(
    'permissão negada impede agendamento e remove lembretes existentes',
    () async {
      final amanha = DateTime.now().add(const Duration(days: 1));
      await servico.sincronizar('conta', [evento(amanha)]);
      expect(pendentes, hasLength(1));
      permitido = false;
      expect(await servico.solicitarPermissao(), isFalse);
      await servico.sincronizar('conta', [evento(amanha)]);
      expect(pendentes, isEmpty);
    },
  );
}
