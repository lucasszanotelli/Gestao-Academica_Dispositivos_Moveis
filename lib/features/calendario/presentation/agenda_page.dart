import 'package:flutter/material.dart';

import '../../atividades/presentation/atividades_page.dart';
import 'calendario_page.dart';

class AgendaPage extends StatelessWidget {
  const AgendaPage({super.key, this.mostrarLista = false, this.diaInicial});

  final bool mostrarLista;
  final DateTime? diaInicial;

  @override
  Widget build(BuildContext context) => DefaultTabController(
    length: 2,
    initialIndex: mostrarLista ? 1 : 0,
    child: Column(
      children: [
        const TabBar(
          tabs: [
            Tab(text: 'Calendário'),
            Tab(text: 'Lista'),
          ],
        ),
        Expanded(
          child: TabBarView(
            children: [
              CalendarioPage(diaInicial: diaInicial),
              const AtividadesPage(),
            ],
          ),
        ),
      ],
    ),
  );
}
