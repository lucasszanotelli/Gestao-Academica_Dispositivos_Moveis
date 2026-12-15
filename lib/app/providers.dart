import 'dart:async';

import '../features/lembretes/data/lembrete_repository.dart';
import '../features/lembretes/data/lembretes_locais.dart';
import '../features/lembretes/domain/lembrete.dart';
import '../features/perfil/domain/coeficiente_rendimento.dart';

import '../features/auth/data/auth_controller.dart';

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
  final id = ref.watch(authProvider.select((s) => s.usuario?.id));
  final database = AppDatabase(databaseName: bancoDaConta(id));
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
  Future<Configuracao> build() async {
    final user = ref.watch(authProvider.select((s) => s.usuario));
    final repository = ref.watch(configuracaoRepositoryProvider);
    final settings = await repository.carregar();
    final merged = Configuracao(
      nomeUsuario: settings.nomeUsuario.isEmpty
          ? user?.displayName ?? ''
          : settings.nomeUsuario,
      dataNascimento: settings.dataNascimento ?? user?.dataNascimento,
      instituicao: settings.instituicao,
      tema: settings.tema,
      notificacoesAtivas: settings.notificacoesAtivas,
      antecedenciaLembrete: settings.antecedenciaLembrete,
    );
    if (merged.nomeUsuario != settings.nomeUsuario ||
        merged.dataNascimento != settings.dataNascimento) {
      await repository.salvar(merged);
    }
    return merged;
  }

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

final lembretesLocaisProvider = Provider((ref) => LembretesLocais());

final planoLembretesProvider =
    FutureProvider<({String? conta, List<Lembrete> lembretes})>((ref) async {
      final conta = ref.watch(
        authProvider.select((estado) => estado.usuario?.uid),
      );
      if (conta == null) return (conta: null, lembretes: const <Lembrete>[]);
      final repository = LembreteRepository(ref.watch(storeProvider));
      final settings = await ref.watch(configuracaoProvider.future);
      if (!settings.notificacoesAtivas) {
        return (conta: conta, lembretes: const <Lembrete>[]);
      }
      final lembretes = await repository.futuros(
        Duration(hours: settings.antecedenciaLembrete),
      );
      return (conta: conta, lembretes: lembretes);
    });

// Invalida famílias completas para refletir também mudanças de vínculo e cascatas.
void atualizarDados(WidgetRef ref) {
  ref.invalidate(periodosProvider);
  ref.invalidate(periodoAtivoProvider);
  ref.invalidate(disciplinasPeriodoProvider);
  ref.invalidate(disciplinaProvider);
  ref.invalidate(atividadesDisciplinaProvider);
  ref.invalidate(avaliacoesDisciplinaProvider);
  ref.invalidate(planoLembretesProvider);
}

final escalaCrProvider = AsyncNotifierProvider<EscalaCrController, EscalaCr>(
  EscalaCrController.new,
);

class EscalaCrController extends AsyncNotifier<EscalaCr> {
  @override
  Future<EscalaCr> build() =>
      ref.watch(configuracaoRepositoryProvider).carregarEscalaCr();

  Future<void> salvar(EscalaCr escala) async {
    final sessao = ref;
    await sessao.read(configuracaoRepositoryProvider).salvarEscalaCr(escala);
    if (sessao.mounted) state = AsyncData(escala);
  }
}

// Todos os períodos, incluindo disciplinas reprovadas com notas completas.
final crGeralProvider = FutureProvider<CoeficienteRendimento>((ref) async {
  final periodos = await ref.watch(periodosProvider.future);
  final disciplinas = <Disciplina>[];
  for (final periodo in periodos) {
    disciplinas.addAll(
      await ref.watch(disciplinasPeriodoProvider(periodo.id!).future),
    );
  }
  final avaliacoes = <int, List<Avaliacao>>{};
  for (final disciplina in disciplinas) {
    avaliacoes[disciplina.id!] = await ref.watch(
      avaliacoesDisciplinaProvider(disciplina.id!).future,
    );
  }
  return CoeficienteRendimento.calcular(disciplinas, avaliacoes);
});
