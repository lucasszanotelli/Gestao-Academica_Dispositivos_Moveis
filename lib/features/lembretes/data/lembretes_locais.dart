import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';
import 'package:timezone/timezone.dart' as tz;

import '../domain/lembrete.dart';

class LembretesLocais {
  LembretesLocais({TargetPlatform? plataforma})
    : _plataforma =
          plataforma ??
          (kIsWeb
              ? null
              : Platform.isAndroid
              ? TargetPlatform.android
              : Platform.isIOS
              ? TargetPlatform.iOS
              : null);

  final TargetPlatform? _plataforma;
  final _plugin = FlutterLocalNotificationsPlugin();
  Future<void>? _inicializacao;
  Future<void> _fila = Future.value();
  String? _conta;
  int _revisao = 0;

  bool get disponivel => _plataforma != null;

  void Function(String payload)? aoAbrir;

  Future<void> _inicializar() async {
    await (_inicializacao ??= _configurar());
  }

  Future<void> _configurar() async {
    try {
      await initializeDateFormatting('pt_BR');
      await _plugin.initialize(
        settings: const InitializationSettings(
          android: AndroidInitializationSettings('ic_lembrete'),
          iOS: DarwinInitializationSettings(
            requestAlertPermission: false,
            requestBadgePermission: false,
            requestSoundPermission: false,
          ),
        ),
        onDidReceiveNotificationResponse: (response) {
          final payload = response.payload;
          if (payload != null) aoAbrir?.call(payload);
        },
      );
    } catch (_) {
      _inicializacao = null;
      rethrow;
    }
  }

  Future<String?> aberturaInicial() async {
    if (!disponivel) return null;
    await _inicializar();
    final detalhes = await _plugin.getNotificationAppLaunchDetails();
    return detalhes?.didNotificationLaunchApp == true
        ? detalhes?.notificationResponse?.payload
        : null;
  }

  Future<bool> solicitarPermissao() async {
    if (!disponivel) return false;
    await _inicializar();
    final android = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    if (android != null) {
      if (await android.areNotificationsEnabled() == true) return true;
      return await android.requestNotificationsPermission() == true;
    }
    final ios = _plugin
        .resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin
        >();
    return await ios?.requestPermissions(alert: true, sound: true) == true;
  }

  Future<bool> _permitido() async {
    final android = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    if (android != null) return await android.areNotificationsEnabled() == true;
    final ios = _plugin
        .resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin
        >();
    return (await ios?.checkPermissions())?.isEnabled == true;
  }

  Future<void> sincronizar(String? conta, List<Lembrete> lembretes) {
    if (!disponivel) return Future.value();
    final revisao = ++_revisao;
    final operacao = _fila.then((_) async {
      if (revisao != _revisao) return;
      await _inicializar();
      if (conta == null || (_conta != null && _conta != conta)) {
        await _plugin.cancelAll();
      }
      _conta = conta;
      if (conta == null || revisao != _revisao) return;
      final permitidos = await _permitido();
      final agora = DateTime.now();
      final proximos = permitidos
          ? lembretes.where((item) => item.horario.isAfter(agora)).toList()
          : <Lembrete>[];
      proximos.sort((a, b) => a.horario.compareTo(b.horario));
      final limite = _plataforma == TargetPlatform.iOS ? 64 : 500;
      final desejados = {
        for (final item in proximos.take(limite)) item.id: item,
      };
      final pendentes = {
        for (final item in await _plugin.pendingNotificationRequests())
          item.id: item,
      };
      for (final id in pendentes.keys) {
        if (revisao != _revisao) return;
        if (!desejados.containsKey(id)) await _plugin.cancel(id: id);
      }
      for (final item in desejados.values) {
        if (revisao != _revisao) return;
        final diaHora = DateFormat(
          'dd/MM, HH:mm',
          'pt_BR',
        ).format(item.compromisso.toLocal());
        final titulo =
            '${item.avaliacao ? 'Avaliação' : 'Entrega'}: ${item.titulo}';
        final corpo = '${item.disciplina} • $diaHora';
        final payload = jsonEncode({
          'conta': conta,
          'compromisso': item.compromisso.millisecondsSinceEpoch,
          'horario': item.horario.millisecondsSinceEpoch,
        });
        final anterior = pendentes[item.id];
        if (anterior?.payload == payload &&
            anterior?.title == titulo &&
            anterior?.body == corpo) {
          continue;
        }
        if (item.horario.isBefore(DateTime.now())) continue;
        await _plugin.zonedSchedule(
          id: item.id,
          title: titulo,
          body: corpo,
          scheduledDate: tz.TZDateTime.from(item.horario, tz.UTC),
          notificationDetails: const NotificationDetails(
            android: AndroidNotificationDetails(
              'lembretes_academicos',
              'Lembretes acadêmicos',
              channelDescription: 'Prazos de atividades e datas de avaliações',
              importance: Importance.high,
              priority: Priority.high,
            ),
          ),
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          payload: payload,
        );
      }
    });
    _fila = operacao.then<void>((_) {}, onError: (Object _, StackTrace _) {});
    return operacao;
  }
}
