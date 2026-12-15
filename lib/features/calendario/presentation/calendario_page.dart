import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/providers.dart';
import '../../../core/widgets/academic_forms.dart';
import '../../../core/widgets/async_content.dart';
import '../../atividades/presentation/atividade_form.dart';
import '../../avaliacoes/presentation/avaliacao_form.dart';
import '../../disciplinas/domain/disciplina.dart';
import '../../disciplinas/presentation/disciplina_form.dart';
import '../../periodos/domain/periodo_letivo.dart';
import 'calendario_mensal.dart';

typedef _Evento = ({
  Disciplina disciplina,
  DateTime data,
  String titulo,
  String tipo,
  IconData icone,
  String detalhes,
});

final _eventosProvider =
    FutureProvider<
      ({
        List<PeriodoLetivo> periodos,
        List<Disciplina> disciplinas,
        List<_Evento> eventos,
      })
    >((ref) async {
      final periodos = await ref.watch(periodosProvider.future);
      final disciplinasPorPeriodo = await Future.wait(
        periodos.map(
          (periodo) =>
              ref.watch(disciplinasPeriodoProvider(periodo.id!).future),
        ),
      );
      final disciplinas = disciplinasPorPeriodo
          .expand((lista) => lista)
          .toList();
      final eventosPorDisciplina = await Future.wait(
        disciplinas.map((disciplina) async {
          final atividades = await ref.watch(
            atividadesDisciplinaProvider(disciplina.id!).future,
          );
          final avaliacoes = await ref.watch(
            avaliacoesDisciplinaProvider(disciplina.id!).future,
          );
          return <_Evento>[
            for (final atividade in atividades)
              (
                disciplina: disciplina,
                data: atividade.dataEntrega.toLocal(),
                titulo: atividade.titulo,
                tipo: 'Atividade • ${atividade.tipo.label}',
                icone: Icons.assignment_outlined,
                detalhes: atividade.descricao.trim().isEmpty
                    ? 'Sem descrição.'
                    : atividade.descricao,
              ),
            for (final avaliacao in avaliacoes)
              (
                disciplina: disciplina,
                data: avaliacao.dataAvaliacao.toLocal(),
                titulo: avaliacao.titulo,
                tipo: 'Avaliação • ${avaliacao.tipo.label}',
                icone: Icons.fact_check_outlined,
                detalhes:
                    'Peso: ${avaliacao.peso}\n${avaliacao.nota == null ? 'Nota pendente' : 'Nota: ${avaliacao.nota}'}',
              ),
          ];
        }),
      );
      final eventos = eventosPorDisciplina.expand((lista) => lista).toList()
        ..sort((a, b) => a.data.compareTo(b.data));
      return (periodos: periodos, disciplinas: disciplinas, eventos: eventos);
    });

class CalendarioPage extends ConsumerStatefulWidget {
  const CalendarioPage({super.key, this.diaInicial});

  final DateTime? diaInicial;

  @override
  ConsumerState<CalendarioPage> createState() => _CalendarioPageState();
}

class _CalendarioPageState extends ConsumerState<CalendarioPage>
    with AutomaticKeepAliveClientMixin {
  late DateTime _dia = DateUtils.dateOnly(widget.diaInicial ?? DateTime.now());
  int? _disciplinaId;

  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return AsyncContent(
      value: ref.watch(_eventosProvider),
      onRetry: () => atualizarDados(ref),
      builder: (dados) {
        final disciplinaId = dados.disciplinas.any((d) => d.id == _disciplinaId)
            ? _disciplinaId
            : null;
        final eventosPorDia = <DateTime, List<_Evento>>{};
        for (final evento in dados.eventos) {
          if (disciplinaId == null || evento.disciplina.id == disciplinaId) {
            final data = DateUtils.dateOnly(evento.data);
            eventosPorDia.putIfAbsent(data, () => []).add(evento);
          }
        }

        final localizations = MaterialLocalizations.of(context);
        final eventosDoDia = eventosPorDia[_dia] ?? const <_Evento>[];
        final theme = Theme.of(context);
        return Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    Text(
                      'Calendário acadêmico',
                      style: theme.textTheme.titleLarge,
                    ),
                    MenuAnchor(
                      builder: (context, controller, child) =>
                          FilledButton.icon(
                            onPressed: () => controller.isOpen
                                ? controller.close()
                                : controller.open(),
                            icon: const Icon(Icons.add),
                            label: const Text('Adicionar'),
                          ),
                      menuChildren: [
                        MenuItemButton(
                          leadingIcon: const Icon(Icons.assignment_outlined),
                          onPressed: () => showEditor(
                            context,
                            AtividadeForm(
                              disciplinaId: disciplinaId,
                              dataInicial: _dia,
                            ),
                          ),
                          child: const Text('Nova atividade'),
                        ),
                        MenuItemButton(
                          leadingIcon: const Icon(Icons.fact_check_outlined),
                          onPressed: dados.disciplinas.isEmpty
                              ? null
                              : () => showEditor(
                                  context,
                                  AvaliacaoForm(
                                    disciplinas: dados.disciplinas,
                                    disciplinaId: disciplinaId,
                                    dataInicial: _dia,
                                  ),
                                ),
                          child: const Text('Nova avaliação'),
                        ),
                        MenuItemButton(
                          leadingIcon: const Icon(Icons.menu_book_outlined),
                          onPressed: () => _adicionarDisciplina(dados.periodos),
                          child: const Text('Nova disciplina'),
                        ),
                      ],
                    ),
                  ],
                ),
                if (dados.disciplinas.isNotEmpty)
                  DropdownButton<int>(
                    value: disciplinaId,
                    hint: const Text('Todas as disciplinas'),
                    isExpanded: true,
                    items: [
                      const DropdownMenuItem(
                        child: Text('Todas as disciplinas'),
                      ),
                      for (final disciplina in dados.disciplinas)
                        DropdownMenuItem(
                          value: disciplina.id,
                          child: Text(
                            disciplina.nome,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                    ],
                    onChanged: (id) => setState(() => _disciplinaId = id),
                  ),
                const SizedBox(height: 12),
                CalendarioMensal(
                  diaSelecionado: _dia,
                  coresPorDia: {
                    for (final entry in eventosPorDia.entries)
                      if (DateUtils.isSameMonth(entry.key, _dia))
                        entry.key.day: [
                          for (final evento in entry.value)
                            Color(evento.disciplina.cor),
                        ],
                  },
                  onDiaSelecionado: (dia) => setState(() => _dia = dia),
                ),
                const SizedBox(height: 20),
                Text(
                  localizations.formatFullDate(_dia),
                  style: theme.textTheme.titleMedium,
                ),
                if (eventosDoDia.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 12),
                    child: Text('Nenhum compromisso neste dia.'),
                  ),
                for (final evento in eventosDoDia)
                  Card(
                    child: ListTile(
                      leading: Icon(
                        evento.icone,
                        color: Color(evento.disciplina.cor),
                      ),
                      title: Text(evento.titulo),
                      subtitle: Text(
                        '${_hora(context, evento.data)} • ${evento.disciplina.nome}\n${evento.tipo}',
                      ),
                      onTap: () => _abrirEvento(context, evento),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _adicionarDisciplina(List<PeriodoLetivo> periodos) async {
    if (periodos.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text(
            'Cadastre um período para adicionar disciplinas.',
          ),
          action: SnackBarAction(
            label: 'Períodos letivos',
            onPressed: () {
              if (mounted) context.push('/periodos');
            },
          ),
        ),
      );
      return;
    }

    final periodoId = periodos.length == 1
        ? periodos.single.id
        : await showDialog<int>(
            context: context,
            builder: (context) => SimpleDialog(
              title: const Text('Período da nova disciplina'),
              children: [
                for (final periodo in periodos)
                  SimpleDialogOption(
                    onPressed: () => Navigator.pop(context, periodo.id),
                    child: Text(periodo.nome),
                  ),
              ],
            ),
          );
    if (!mounted || periodoId == null) return;
    await showEditor(context, DisciplinaForm(periodoId: periodoId));
  }

  String _hora(BuildContext context, DateTime data) => MaterialLocalizations.of(
    context,
  ).formatTimeOfDay(TimeOfDay.fromDateTime(data), alwaysUse24HourFormat: true);

  void _abrirEvento(BuildContext context, _Evento evento) {
    final data = MaterialLocalizations.of(context).formatFullDate(evento.data);
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        scrollable: true,
        title: Text(evento.titulo),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(evento.disciplina.nome),
            Text(evento.tipo),
            Text('$data • ${_hora(context, evento.data)}'),
            const SizedBox(height: 16),
            Text(evento.detalhes),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Fechar'),
          ),
        ],
      ),
    );
  }
}
