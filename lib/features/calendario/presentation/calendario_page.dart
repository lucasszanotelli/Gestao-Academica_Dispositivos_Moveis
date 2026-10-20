import 'package:flutter/material.dart';

import '../../../core/widgets/feature_page.dart';

class CalendarioPage extends StatelessWidget {
  const CalendarioPage({super.key});

  @override
  Widget build(BuildContext context) => const FeaturePage(
    icon: Icons.calendar_month_outlined,
    title: 'Calendário acadêmico',
    description: 'Em breve, consulte aqui os prazos de suas atividades e as datas das avaliações em um calendário mensal.',
  );
}
