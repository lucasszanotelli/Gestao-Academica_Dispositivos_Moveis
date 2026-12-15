import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gestao_academica/app/providers.dart';
import 'package:gestao_academica/features/auth/data/auth_controller.dart';
import 'package:gestao_academica/features/auth/data/firebase_auth_service.dart';

import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:gestao_academica/core/database/app_database.dart';
import 'package:gestao_academica/core/database/sqlite_store.dart';
import 'package:gestao_academica/features/configuracoes/data/configuracao_repository.dart';
import 'package:gestao_academica/features/configuracoes/domain/configuracao.dart';
import 'package:gestao_academica/features/perfil/domain/coeficiente_rendimento.dart';

class RegisteredController extends AuthController {
  @override
  SessaoGoogle build() => SessaoGoogle(
    usuario: UsuarioGoogle(
      uid: 'email-123',
      id: 'email-123',
      displayName: 'Marina',
      dataNascimento: DateTime(2000, 2, 29),
    ),
  );
}

void main() {
  sqfliteFfiInit();

  test('migração v1 preserva dados e perfil persiste ao reabrir', () async {
    final dir = await Directory.systemTemp.createTemp('perfil_test_');
    final location = '${dir.path}/app.db';
    final old = await databaseFactoryFfi.openDatabase(
      location,
      options: OpenDatabaseOptions(
        version: 1,
        onCreate: (db, _) async {
          await db.execute(
            "CREATE TABLE configuracoes (id INTEGER PRIMARY KEY, nome_usuario TEXT, tema TEXT, notificacoes_ativas INTEGER, antecedencia_lembrete INTEGER)",
          );
          await db.execute(
            "INSERT INTO configuracoes VALUES (1, 'Lucas', 'escuro', 1, 24)",
          );
          await db.execute(
            'CREATE TABLE registro_existente (id INTEGER PRIMARY KEY)',
          );
          await db.execute('INSERT INTO registro_existente VALUES (42)');
        },
      ),
    );
    await old.close();
    var database = AppDatabase(
      factory: databaseFactoryFfi,
      databasePath: location,
    );
    addTearDown(() async {
      await database.close();
      await dir.delete(recursive: true);
    });
    var repository = ConfiguracaoRepository(SqliteStore(database));
    final original = await repository.carregar();
    expect(original.nomeUsuario, 'Lucas');
    expect(original.tema, TemaApp.escuro);
    expect(original.instituicao, '');
    expect(original.dataNascimento, isNull);
    expect(await repository.carregarEscalaCr(), EscalaCr.dez);
    await repository.salvarEscalaCr(EscalaCr.cem);
    expect(
      (await (await database.database).query('registro_existente'))
          .single['id'],
      42,
    );
    await repository.salvar(
      Configuracao(
        nomeUsuario: 'Lucas',
        instituicao: 'IFES',
        dataNascimento: DateTime(2000, 2, 29),
        tema: original.tema,
      ),
    );
    await database.close();
    database = AppDatabase(factory: databaseFactoryFfi, databasePath: location);
    repository = ConfiguracaoRepository(SqliteStore(database));
    final perfil = await repository.carregar();
    expect(perfil.instituicao, 'IFES');
    expect(perfil.dataNascimento, DateTime(2000, 2, 29));
    expect(perfil.tema, TemaApp.escuro);
    expect(await repository.carregarEscalaCr(), EscalaCr.cem);
  });
  test(
    'perfil do cadastro preenche SQLite e preserva alterações locais',
    () async {
      final database = AppDatabase(
        factory: databaseFactoryFfi,
        databasePath: inMemoryDatabasePath,
      );
      final container = ProviderContainer(
        overrides: [
          databaseProvider.overrideWithValue(database),
          authProvider.overrideWith(RegisteredController.new),
        ],
      );
      addTearDown(() async {
        container.dispose();
        await database.close();
      });
      final perfil = await container.read(configuracaoProvider.future);
      expect(perfil.nomeUsuario, 'Marina');
      final repository = ConfiguracaoRepository(SqliteStore(database));
      final saved = await repository.carregar();
      expect(saved.dataNascimento, DateTime(2000, 2, 29));
      await repository.salvar(
        Configuracao(
          nomeUsuario: 'Mari',
          instituicao: 'IFES',
          dataNascimento: DateTime(2001, 3, 1),
        ),
      );
      container.invalidate(configuracaoProvider);
      final reloaded = await container.read(configuracaoProvider.future);
      expect(reloaded.nomeUsuario, 'Mari');
      expect(reloaded.dataNascimento, DateTime(2001, 3, 1));
      expect(reloaded.instituicao, 'IFES');
    },
  );
}
