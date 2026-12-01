import 'package:flutter/material.dart';

class CalendarioMensal extends StatelessWidget {
  const CalendarioMensal({
    super.key,
    required this.diaSelecionado,
    required this.coresPorDia,
    required this.onDiaSelecionado,
  });

  final DateTime diaSelecionado;
  final Map<int, List<Color>> coresPorDia;
  final ValueChanged<DateTime> onDiaSelecionado;

  @override
  Widget build(BuildContext context) {
    final localizations = MaterialLocalizations.of(context);
    final theme = Theme.of(context);
    final DateTime(:year, :month) = diaSelecionado;
    final offset = DateUtils.firstDayOffset(year, month, localizations);
    final diasNoMes = DateUtils.getDaysInMonth(year, month);
    final hoje = DateTime.now();

    return Card(
      margin: EdgeInsets.zero,
      child: Column(
        children: [
          Row(
            children: [
              IconButton(
                tooltip: 'Mês anterior',
                onPressed: () => onDiaSelecionado(DateTime(year, month - 1)),
                icon: const Icon(Icons.chevron_left),
              ),
              Expanded(
                child: Text(
                  localizations.formatMonthYear(diaSelecionado),
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleMedium,
                ),
              ),
              IconButton(
                tooltip: 'Próximo mês',
                onPressed: () => onDiaSelecionado(DateTime(year, month + 1)),
                icon: const Icon(Icons.chevron_right),
              ),
            ],
          ),
          Row(
            children: [
              for (var i = 0; i < DateTime.daysPerWeek; i++)
                Expanded(
                  child: Text(
                    localizations.narrowWeekdays[(localizations
                                .firstDayOfWeekIndex +
                            i) %
                        DateTime.daysPerWeek],
                    textAlign: TextAlign.center,
                    style: theme.textTheme.labelMedium,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 4),
          GridView.builder(
            padding: EdgeInsets.zero,
            primary: false,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: DateTime.daysPerWeek,
              mainAxisExtent: 26 + MediaQuery.textScalerOf(context).scale(22),
            ),
            itemCount: offset + diasNoMes,
            itemBuilder: (context, index) {
              if (index < offset) return const SizedBox.shrink();
              final data = DateTime(year, month, index - offset + 1);
              return _CelulaDia(
                data: data,
                selecionado: DateUtils.isSameDay(data, diaSelecionado),
                hoje: DateUtils.isSameDay(data, hoje),
                cores: coresPorDia[data.day] ?? const [],
                onTap: () => onDiaSelecionado(data),
              );
            },
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}

class _CelulaDia extends StatelessWidget {
  const _CelulaDia({
    required this.data,
    required this.selecionado,
    required this.hoje,
    required this.cores,
    required this.onTap,
  });

  final DateTime data;
  final bool selecionado;
  final bool hoje;
  final List<Color> cores;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final localizations = MaterialLocalizations.of(context);
    final forma = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(8),
      side: hoje ? BorderSide(color: colors.primary) : BorderSide.none,
    );
    final coresDistintas = cores.toSet();
    final contagem = cores.length == 1
        ? '1 compromisso'
        : '${cores.length} compromissos';

    return Semantics(
      label: '${localizations.formatFullDate(data)}, $contagem',
      selected: selecionado,
      button: true,
      onTap: onTap,
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsets.all(2),
        child: Ink(
          decoration: ShapeDecoration(
            color: selecionado ? colors.primaryContainer : null,
            shape: forma,
          ),
          child: InkWell(
            onTap: onTap,
            customBorder: forma,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    localizations.formatDecimal(data.day),
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: selecionado ? colors.onPrimaryContainer : null,
                    ),
                  ),
                ),
                SizedBox(
                  height: 10,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Row(
                      children: [
                        for (final cor in coresDistintas.take(3))
                          Container(
                            key: ValueKey((data, cor)),
                            width: 7,
                            height: 7,
                            margin: const EdgeInsets.symmetric(horizontal: 1),
                            decoration: BoxDecoration(
                              color: cor,
                              shape: BoxShape.circle,
                            ),
                          ),
                        if (coresDistintas.length > 3)
                          const Icon(Icons.add, size: 10),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
