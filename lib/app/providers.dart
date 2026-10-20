import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/database/app_database.dart';
import '../core/database/sqlite_store.dart';
import '../features/atividades/data/atividade_repository.dart';
import '../features/avaliacoes/data/avaliacao_repository.dart';
import '../features/configuracoes/data/configuracao_repository.dart';
import '../features/configuracoes/domain/configuracao.dart';
import '../features/disciplinas/data/disciplina_repository.dart';
import '../features/disciplinas/domain/disciplina.dart';
import '../features/atividades/domain/atividade.dart';
import '../features/avaliacoes/domain/avaliacao.dart';
import '../features/periodos/data/periodo_repository.dart';
import '../features/periodos/domain/periodo_letivo.dart';

final databaseProvider = Provider<AppDatabase>((ref) {
  final database = AppDatabase();
  ref.onDispose(() => unawaited(database.close()));
  return database;
});

final storeProvider = Provider(
  (ref) => SqliteStore(ref.watch(databaseProvider)),
);
final periodoRepositoryProvider = Provider(
  (ref) => PeriodoRepository(ref.watch(storeProvider)),
);
final disciplinaRepositoryProvider = Provider(
  (ref) => DisciplinaRepository(ref.watch(storeProvider)),
);
final atividadeRepositoryProvider = Provider(
  (ref) => AtividadeRepository(ref.watch(storeProvider)),
);
final avaliacaoRepositoryProvider = Provider(
  (ref) => AvaliacaoRepository(ref.watch(storeProvider)),
);
final configuracaoRepositoryProvider = Provider(
  (ref) => ConfiguracaoRepository(ref.watch(storeProvider)),
);

final periodoAtivoProvider = FutureProvider<PeriodoLetivo?>(
  (ref) => ref.watch(periodoRepositoryProvider).ativo(),
);
final periodosProvider = FutureProvider<List<PeriodoLetivo>>(
  (ref) => ref.watch(periodoRepositoryProvider).listar(),
);

final configuracaoProvider =
    AsyncNotifierProvider<ConfiguracaoController, Configuracao>(
      ConfiguracaoController.new,
    );

class ConfiguracaoController extends AsyncNotifier<Configuracao> {
  @override
  Future<Configuracao> build() =>
      ref.watch(configuracaoRepositoryProvider).carregar();

  Future<void> salvar(Configuracao value) async {
    // Só publica o novo estado depois de persistir com sucesso.
    await ref.read(configuracaoRepositoryProvider).salvar(value);
    state = AsyncData(value);
  }
}

final disciplinasPeriodoProvider = FutureProvider.family<List<Disciplina>, int>(
  (ref, id) => ref.watch(disciplinaRepositoryProvider).listar(id),
);
final disciplinaProvider = FutureProvider.family<Disciplina?, int>(
  (ref, id) => ref.watch(disciplinaRepositoryProvider).buscar(id),
);
final disciplinasAtivasProvider = FutureProvider<List<Disciplina>>((ref) async {
  final periodo = await ref.watch(periodoAtivoProvider.future);
  if (periodo == null) return [];
  return ref.watch(disciplinasPeriodoProvider(periodo.id!).future);
});
final atividadesDisciplinaProvider =
    FutureProvider.family<List<Atividade>, int>(
      (ref, id) => ref.watch(atividadeRepositoryProvider).listar(id),
    );
final avaliacoesDisciplinaProvider =
    FutureProvider.family<List<Avaliacao>, int>(
      (ref, id) => ref.watch(avaliacaoRepositoryProvider).listar(id),
    );
final atividadesAtivasProvider = FutureProvider<List<Atividade>>((ref) async {
  final disciplinas = await ref.watch(disciplinasAtivasProvider.future);
  final lists = await Future.wait(
    disciplinas.map(
      (d) => ref.watch(atividadesDisciplinaProvider(d.id!).future),
    ),
  );
  return lists.expand((a) => a).toList()
    ..sort((a, b) => a.dataEntrega.compareTo(b.dataEntrega));
});

// Invalida famílias completas para refletir também mudanças de vínculo e cascatas.
void atualizarDados(WidgetRef ref) {
  ref.invalidate(periodosProvider);
  ref.invalidate(periodoAtivoProvider);
  ref.invalidate(disciplinasPeriodoProvider);
  ref.invalidate(disciplinaProvider);
  ref.invalidate(atividadesDisciplinaProvider);
  ref.invalidate(avaliacoesDisciplinaProvider);
}
