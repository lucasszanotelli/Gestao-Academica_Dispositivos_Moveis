import 'package:flutter/material.dart';

import '../../atividades/presentation/atividades_page.dart';
import 'calendario_page.dart';

class AgendaPage extends StatelessWidget {
  const AgendaPage({super.key, this.mostrarLista = false});

  final bool mostrarLista;

  @override
  Widget build(BuildContext context) => DefaultTabController(
    length: 2,
    initialIndex: mostrarLista ? 1 : 0,
    child: const Column(
      children: [
        TabBar(
          tabs: [
            Tab(text: 'Calendário'),
            Tab(text: 'Lista'),
          ],
        ),
        Expanded(
          child: TabBarView(children: [CalendarioPage(), AtividadesPage()]),
        ),
      ],
    ),
  );
}
