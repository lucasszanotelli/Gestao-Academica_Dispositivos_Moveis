# Requisitos — Gestão Acadêmica

Fonte: prompt fornecido pelo usuário. O desenvolvimento segue cinco fases, conforme
sua instrução final: começar pela fundação e não implementar todas de uma vez.
**Estado atual: fases 1 e 2 implementadas, com Agenda, lembretes locais no Android e simulador de notas já disponíveis.**

## Requisitos funcionais

| ID | Requisito e regras de aceitação | Estado nesta entrega |
| --- | --- | --- |
| RF01 | CRUD de períodos com nome, início e fim; início ≤ fim; somente um ativo; consulta ao histórico; exclusão com disciplinas exige confirmação explícita da remoção de todos os dados vinculados. | CRUD, consulta ao histórico, seleção ativa e confirmação de cascata implementados. |
| RF02 | CRUD de disciplinas por período; nome obrigatório, professor opcional, carga opcional positiva, cor, média mínima 0–10; detalhes com atividades e avaliações. | CRUD, validações e detalhes implementados; vínculo ao período preservado na edição. |
| RF03 | CRUD de atividades; título, descrição, disciplina existente, tipo, prazo com hora, prioridade baixa/média/alta, situação e data de conclusão; concluir/reabrir; ordenar por prazo; identificar atrasadas; filtros por disciplina, prioridade, status e prazo. | CRUD, concluir/reabrir, prioridade, prazo e identificação de atraso implementados. Filtros na Fase 3. |
| RF04 | CRUD de avaliações e notas; disciplina, título, tipo, data/hora, peso positivo, nota opcional 0–10; média ponderada ignora avaliações sem nota; pesos total/avaliado; média parcial identificada; resultado definitivo somente com todas as notas, comparando a média mínima da disciplina. | CRUD de avaliações e notas, médias parcial/final, pesos e comparação com a média mínima implementados. |
| RF04a | Simular notas em avaliações futuras ou ainda sem nota, calcular a média projetada e a nota média necessária nas avaliações restantes. | Disponível nos detalhes da disciplina. Cenários mantidos em memória durante a simulação. |
| RF05 | Calendário mensal navegável; dias com eventos; compromissos do dia; distinguir atividades e avaliações; detalhes e filtro por disciplina; eventos derivados sem registros duplicados. | Destino de navegação pronto; funcionalidade na Fase 3. |
| RF06 | Dashboard do período ativo com saudação, nome do período, totais de disciplinas e atividades pendentes/atrasadas/concluídas; próximas atividades e avaliações em ordem cronológica; adição rápida; indicadores persistidos e atualizados após mutações; estados vazios. | Saudação, período ativo, estados vazios e adição rápida prontos; indicadores e próximos compromissos na Fase 3. |
| RF07 | Notificações locais de atividades e avaliações; ativar/desativar, antecedências 1h/1d/3d; pedir permissões e informar negação; nunca agendar no passado; atualizar ao editar, cancelar ao excluir/concluir; evitar duplicação. | Controles de 1h/1d/3d, solicitação de permissão e reagendamento implementados no Android. Tocar no lembrete abre o dia do compromisso na Agenda. |
| RF08 | Persistir nome de exibição, tema claro/escuro/automático, notificações e antecedência; informações sobre o app. | Nome, temas, sobre e preferências de lembretes funcionais. |
| RF09 | SQLite offline com CRUD de períodos, disciplinas, atividades, avaliações/notas e preferências; relações, integridade referencial, índices e cascata confirmada na interface. Datas consistentes e exibição local. | Banco e repositórios testados, com confirmações visuais de exclusões implementadas. |
| RF10 | Busca de disciplinas por nome, atividades por título; filtros por disciplina, prioridade, situação e atraso; limpar filtros. | Fase 3. |

### Tipos e valores

- Atividades: Trabalho, Exercício, Projeto, Leitura, Seminário, Outra atividade.
- Prioridades: Baixa, Média, Alta. Situações: Pendente, Concluída.
- Avaliações: Prova, Trabalho avaliativo, Seminário, Projeto, Avaliação prática, Outros.
- Notas e médias mínimas: 0 a 10. Pesos: maiores que zero.
- Média parcial = soma(nota × peso) / soma(pesos das avaliações com nota).
- Sem notas registradas, a média fica ausente; não converter ausência em zero.
- Sem avaliações, não declarar aprovação nem reprovação definitiva.
- Períodos aceitam início e término no mesmo dia.

## Requisitos não funcionais

| ID | Requisito | Aplicação e pendências |
| --- | --- | --- |
| RNF01 | Interface intuitiva, navegação consistente, botões claros, feedback, erros compreensíveis, confirmação destrutiva e estados vazios orientadores. | Shell, preferências, mensagens e nova tentativa implementados. Confirmações destrutivas implementadas. |
| RNF02 | Banco assíncrono sem bloquear UI, evitar consultas e reconstruções desnecessárias, desempenho com centenas de registros. | Conexão compartilhada, providers e índices implementados. Avaliação de volume acompanha listas completas. |
| RNF03 | Android, áreas seguras, diferentes resoluções e funcionamento sem internet. | SafeArea e layouts roláveis; banco local. Validação em dispositivo pendente. |
| RNF04 | Nomes claros, separação apresentação/domínio/dados, organização por feature, componentes reutilizáveis, decisões documentadas e arquivos de tamanho razoável. | Estrutura e decisões descritas no README. |
| RNF05 | Validar entradas, tratar erros de persistência, manter integridade, notas/datas válidas e preservar dados em atualizações normais. | Validações de domínio, constraints e transações; esquema v1 sem recriação. Migrações futuras deverão ter testes. |
| RNF06 | Escalonamento de texto, contraste, rótulos acessíveis, toque adequado e status comunicados além da cor. | Componentes Material, textos descritivos e teste com escala 2. TalkBack e revisão completa pendentes. |

## Telas e navegação

Quatro destinos inferiores com histórico próprio: Início, Disciplinas, Atividades e
Calendário. Períodos e Configurações ficam no menu do cabeçalho. Avaliações serão
acessíveis pelos detalhes da disciplina e por adição rápida no dashboard.

Telas finais: Dashboard; Disciplinas; Detalhes da disciplina; Atividades; Cadastro e
edição de atividade; Avaliações; Cadastro e edição de avaliação; Calendário;
Períodos letivos; Configurações. Cadastros auxiliares de disciplinas e períodos
também são necessários. O calendário permanece preparatório; as telas de cadastro e edição usam diálogos
roláveis que preservam o contexto da lista de origem.

## Persistência e exclusões

- Período 1:N Disciplina; Disciplina 1:N Atividade e 1:N Avaliação.
- Configuração única com nome, tema, notificações e antecedência em horas.
- Chaves estrangeiras e cascatas habilitadas. Exclusões destrutivas na interface
  pedem confirmação e explicam o impacto nos dados vinculados.
- Instantes em UTC/epoch e dias civis dos períodos em ISO sem conversão de fuso.
- Sem dados fictícios permanentes, backend, autenticação externa ou dependência de rede.

## Plano de testes e critérios de aceitação

| Caso mínimo do prompt | Situação |
| --- | --- |
| 1. Cadastro de período | Testado no repositório e no fluxo de formulário. |
| 2. Alteração do período ativo | Testada, inclusive rollback em falhas. |
| 3. Disciplina vinculada a período | Testada, inclusive rejeição a vínculos inexistentes. |
| 4. Cadastro de atividade | Testado no repositório. |
| 5. Conclusão e reabertura | Testadas no domínio e no banco. |
| 6. Identificação de atraso | Testada no domínio, incluindo limite do prazo. |
| 7. Cadastro de avaliação | Testado com nota ausente e edição de nota. |
| 8. Média ponderada | Testado no domínio e na atualização dos resultados na interface. |
| 9. Nota ausente fora da média parcial | Persistência de nulo, cálculo parcial e transição entre resultados parcial/final testados. |
| 10. Exclusão de vinculados | Testada com confirmação do repositório e cascata. |
| 11. Persistência | Testada em arquivo real após fechar/reabrir todas as entidades. |
| 12. Filtros | Pendente, Fase 3. |
| 13. Indicadores do dashboard | Pendente, Fase 3. |

Também são testados validações, constraints SQL, preferências, navegação,
tratamento de falha e texto ampliado. Os fluxos acadêmicos essenciais já estão disponíveis. A versão completa somente
será aceita após validar também calendário, dashboard, persistência,
uso offline, testes aprovados, aparência e notificações implementadas. Não se
considera a aprovação dos testes da fundação como aprovação da aplicação completa.

## Fases restantes

1. Fundação: concluída.
2. Essenciais: concluída, com CRUD na interface, notas, médias e testes relacionados.
3. Integração: dashboard, calendário, pesquisa e filtros.
4. Recursos móveis: notificações, permissões e antecedência implementadas no Android, com revisão de aparência pendente.
5. Qualidade: testes finais, navegação, dispositivo Android, documentação e APK.
