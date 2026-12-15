# Gestão Acadêmica

Aplicativo móvel offline para estudantes universitários organizarem períodos,
disciplinas, atividades, avaliações, notas e compromissos. Projeto acadêmico da
disciplina de Desenvolvimento de Aplicativos para Dispositivos Móveis.

## Entrega atual: Fases 1 e 2

A base e as funcionalidades essenciais estão implementadas. O desenvolvimento
continua incremental, com Agenda, lembretes locais no Android e simulador de notas já disponíveis.

Implementado:

- Material Design 3 em português, temas claro, escuro e automático.
- Navegação inferior com Início, Disciplinas, Atividades e Calendário.
- CRUD de períodos e seleção atômica de um único período ativo.
- Consulta a disciplinas de períodos anteriores, mantendo seus vínculos.
- CRUD de disciplinas com professor, carga horária, cor e média mínima.
- Detalhes da disciplina com atividades, avaliações e resultados.
- CRUD de atividades com descrição, tipo, disciplina, prazo, prioridade e situação.
- Concluir e reabrir atividades; identificação textual e visual de atraso.
- CRUD de avaliações com tipo, data/hora, peso e nota opcional editável.
- Média ponderada parcial/final, pesos previsto/avaliado e comparação com a média
  mínima somente quando todas as avaliações cadastradas tiverem nota.
- Atalhos para criar atividades e avaliações na tela inicial.
- Formulários com validação, inclusive decimais com vírgula, feedback de salvamento,
  proteção contra cliques repetidos e confirmação de exclusões com aviso de cascata.
- Atualização das consultas após cadastros, alterações, conclusões e exclusões.
- SQLite offline, integridade referencial e preferências de nome e tema persistidas.

## Como usar

1. Em **Início → Períodos letivos**, toque em **Novo período** e deixe-o ativo.
2. Em **Disciplinas**, crie uma disciplina. Toque nela para consultar seus detalhes.
3. Adicione avaliações e informe notas quando estiverem disponíveis. Deixe a nota
   vazia para avaliações ainda não corrigidas; a média passa a ser parcial.
4. Cadastre atividades pela disciplina, pela aba Atividades ou pelos atalhos do
   início. Abra o menu de três pontos para editar, concluir, reabrir ou excluir.
5. No menu superior, consulte períodos anteriores ou personalize nome e aparência.

A listagem de atividades do período ativo inclui pendentes e concluídas, ordenadas
por prazo. A **Agenda → Calendário** reúne atividades e avaliações por dia.

**Configurações → Lembretes locais** permite escolher 1 hora, 1 dia ou 3 dias de
antecedência. Salve as preferências e autorize as notificações quando o Android
pedir. O sistema pode atrasar a entrega do aviso. Ao tocar nele, a Agenda abre
no dia do compromisso.

Em **Disciplinas → Detalhes → Simular notas**, deixe os campos em branco para
ver a nota necessária nas avaliações restantes, ou preencha notas hipotéticas
para projetar a média. É preciso ter uma avaliação cadastrada sem nota para
simular. Fechar o simulador descarta o cenário.

## Tecnologias

Flutter 3.47.1 / Dart 3.13.1, Riverpod 3, `go_router`, `sqflite`, `intl` e
`flutter_localizations`. Os lembretes usam `flutter_local_notifications`.
Testes usam `flutter_test` e `sqflite_common_ffi` (SQLite real no host).
As versões resolvidas estão fixadas em `pubspec.lock`.

## Requisitos para executar

- Flutter estável compatível com Dart 3.13.1 ou superior.
- Android Studio, Android SDK, platform-tools e command-line tools.
- SDK de compilação compatível com o Flutter instalado (36 ou superior).
- JDK 21 para o Gradle/AGP configurado neste projeto; código Android com alvo Java 17.
- Emulador ou aparelho com Android 7.0 / API 24 ou superior.
- Internet apenas para obter ferramentas e dependências durante o desenvolvimento.

A API mínima é 24, conforme exigido pelos plugins Firebase e Google Sign-In.
O pacote Dart se chama `gestao_academica` e o nome exibido é **Gestão Acadêmica**.
Os identificadores nativos e o arquivo SQLite foram preservados para manter os dados
de instalações existentes. A pasta do workspace continua `untitled1`; não é
necessário movê-la para executar o projeto. Os módulos da IDE foram renomeados.

## Instalação

Na raiz do projeto:

```bash
flutter pub get
flutter doctor -v
```

Instale o SDK Flutter fora do repositório e adicione a pasta `bin` do SDK ao PATH
do terminal. Configure o mesmo SDK na IDE. `android/local.properties` é local à máquina.
Instale os componentes ausentes pelo SDK Manager e aceite as licenças com
`flutter doctor --android-licenses` quando as command-line tools estiverem disponíveis.

## Emulador Android

Crie e inicie um dispositivo virtual no Device Manager do Android Studio:

```bash
flutter emulators
flutter emulators --launch ID_DO_EMULADOR
flutter devices
flutter run -d ID_DO_DISPOSITIVO
```

## Dispositivo físico

Ative as opções de desenvolvedor e a depuração USB, conecte o aparelho, autorize o
computador na tela do Android e execute `flutter devices`, seguido de
`flutter run -d ID_DO_DISPOSITIVO`.

## Estrutura

```text
lib/
  main.dart                    # Inicialização e ProviderScope
  app/
    app.dart                   # Localização e aplicação do tema
    providers.dart             # Injeção de repositórios e estado assíncrono
    router/                    # Rotas e shell com navegação inferior
    theme/                     # Material 3 claro/escuro
  core/
    database/                  # Conexão, esquema v1 e operações SQLite comuns
    errors/                    # Erros de validação/persistência
    utils/                     # Validações e dias civis
    widgets/                   # Estados assíncronos, formulários, datas e ações
  features/
    periodos/                  # domain, data, presentation
    disciplinas/               # domain, data, presentation
    atividades/                # domain, data, presentation
    avaliacoes/                # domain, data, presentation e cálculo de médias
    configuracoes/             # domain, data, presentation
    dashboard/presentation/
    calendario/presentation/
test/
  domain/                      # Validações e médias ponderadas
  data/repositories_test.dart  # SQLite real
  presentation/                # Fluxos de formulários e atualização de estado
  widget_test.dart             # Navegação e preferências
```

O domínio contém entidades imutáveis e validações, sem Flutter ou SQLite. Dados
contêm SQL e mapeamento; apresentação usa providers para acessar repositórios.
Não há geração de código ou abstrações de repositório sem necessidade. Operações
SQL são assíncronas; a conexão é compartilhada inclusive durante a abertura.
As mutações acadêmicas chamam `atualizarDados` após persistir, invalidando também
as famílias de consultas para refletir mudanças de vínculo e exclusões em cascata.

## Modelo de dados

```text
periodos 1 ─── N disciplinas 1 ─── N atividades
                            └──── N avaliacoes
configuracoes (linha única, id = 1)
```

| Tabela | Campos principais |
| --- | --- |
| periodos | id, nome, data_inicio, data_fim, ativo |
| disciplinas | id, periodo_id, nome, professor, carga_horaria, cor, media_minima |
| atividades | id, disciplina_id, titulo, descricao, tipo, data_entrega, prioridade, concluida, data_conclusao |
| avaliacoes | id, disciplina_id, titulo, tipo, data_avaliacao, peso, nota opcional |
| configuracoes | id, nome_usuario, tema, notificacoes_ativas, antecedencia_lembrete |

O arquivo `organiza_academico.db` fica no diretório privado de bancos do aplicativo.
`PRAGMA foreign_keys = ON` é executado em cada abertura. Vínculos possuem índices
e `ON DELETE CASCADE`; um índice único parcial limita a um período ativo.
A interface de exclusão explica a cascata e pede confirmação antes de chamar os
repositórios. O repositório de períodos também rejeita a exclusão
com vínculos sem `confirmarDadosVinculados: true`.

Períodos usam dias civis ISO `AAAA-MM-DD`, sem fuso. Compromissos e conclusões usam
milissegundos desde Unix epoch (instantes UTC), convertidos para horário local na
leitura. A antecedência dos lembretes é armazenada em **horas** (1, 24 ou 72).
Enums são persistidos pelos nomes estáveis, independentemente do texto traduzido.

O esquema é versionado. Futuras alterações devem aumentar `databaseVersion` e
adicionar migrações incrementais em `onUpgrade`, com testes de preservação. Não
usar exclusão/recriação do banco como atualização. Reabrir a versão atual não
altera nem reinicializa registros. Desinstalar ou limpar os dados do Android
remove o banco; exportação e backup ainda não fazem parte do escopo.

## Regras principais

Já aplicadas no domínio e, quando pertinente, por constraints SQL:

- Nomes/títulos obrigatórios; período com início menor ou igual ao término.
- Disciplina exige período existente, carga positiva quando preenchida e média 0–10.
- Atividades e avaliações exigem disciplina existente.
- Peso positivo e finito; nota opcional, finita e entre 0 e 10.
- Conclusão exige data de conclusão; reabertura remove essa data.
- Pendente com prazo anterior ao instante atual é atrasada.
- Troca do período ativo é transacional; uma falha preserva o ativo anterior.

A média é `soma(nota × peso) / soma(pesos com nota)`. Avaliações sem
nota não entram na média parcial; ela não autoriza aprovação definitiva. A interface
exibe pesos previsto e avaliado e compara com a média mínima somente quando todas
as avaliações têm nota. Sem avaliações, não há média nem resultado definitivo. A
comparação usa o valor calculado sem arredondamento; o texto exibe até duas casas.

## Verificação

```bash
dart format --output=none --set-exit-if-changed lib test
flutter analyze
flutter test
flutter build apk --debug
```

Os testes de dados usam banco em memória e arquivo temporário para verificar
fechamento/reabertura, sem escrever no banco do aplicativo. Cobrem CRUD, vínculos,
ativação e rollback, datas, conclusão/reabertura e cascatas. Testes de widget usam
providers controlados para navegação, erros e preferências; a persistência dessas
preferências é verificada separadamente no SQLite. Também se verifica texto
ampliado em tela de 360 pixels. A Fase 2 acrescenta testes de médias, validação dos formulários, cadastro e edição
de notas, conclusão/reabertura, cancelamento de exclusão, atualização das listas,
troca de período e consulta ao histórico. Os testes de interface usam repositórios
controlados; a persistência real é validada separadamente. Filtros e indicadores
serão testados na Fase 3.

## Limitações e próximas fases

- **Fase 3:** dashboard calculado, calendário mensal, buscas e filtros.
- **Fase 4:** permissões, agendamento/reagendamento/cancelamento de notificações;
  preferências de antecedência e tratamento de permissão negada.
- **Fase 5:** ampliar testes, validar em Android e preparar APK de apresentação.

Android é a plataforma principal. Os diretórios das demais plataformas foram
preservados, mas web/Linux/Windows não têm adaptador SQLite de produção nesta
entrega. Não confundir o SQLite FFI usado nos testes com suporte a desktop.
A compilação Android é verificada com `flutter build apk --debug`. O diagnóstico
local aponta command-line tools ausentes e licenças não verificáveis, embora a
compilação tenha funcionado com os componentes já instalados. Testes completos de
usabilidade e notificações em dispositivo fazem parte das próximas fases.

Possibilidades futuras, fora da versão inicial: exportação e restauração local,
melhorias de acessibilidade validadas com TalkBack e suporte explícito a outras
plataformas. Os requisitos completos e seu estado estão em `REQUISITOS.md`.

## Login com Google e Firebase

Em **Configurações → Entrar com Google**, o app autentica pelo Firebase Authentication
e salva nome, e-mail, foto e data de atualização em `users/{firebaseUid}` no Cloud
Firestore. Tokens não são gravados no banco. A sessão é restaurada pelo Firebase.
Se o perfil não puder ser salvo, a conta permanece conectada e a interface oferece
**Salvar perfil novamente**.

Disciplinas, períodos, atividades, notas e preferências continuam no SQLite local,
separados pelo ID Google da conta para preservar os bancos existentes. Ao sair,
o app volta ao banco sem login. Não há sincronização dos dados acadêmicos entre
aparelhos nem migração automática dos dados sem login.

### Configurar o projeto Firebase

1. Crie ou selecione seu projeto no [Firebase Console](https://console.firebase.google.com/).
2. Em **Authentication → Sign-in method**, ative **Google** e defina o e-mail de suporte.
3. Crie um banco **Cloud Firestore**. Publique o conteúdo de `firestore.rules` na
   aba **Regras**; cada usuário só pode acessar o próprio perfil. Não use regras públicas.
4. Instale as CLIs, autentique e configure os aplicativos:

   ```bash
   npm install -g firebase-tools
   firebase login
   dart pub global activate flutterfire_cli
   flutterfire configure --project=SEU_PROJECT_ID --platforms=android,ios,macos
   ```

   Selecione apenas as plataformas que for utilizar. Esse comando substitui o arquivo
   preparatório `lib/firebase_options.dart` pelos identificadores reais do projeto e
   gera os arquivos de configuração das plataformas. Execute novamente ao alterar
   plataformas ou habilitar a integração Google.
5. Para Android, registre o pacote atual `com.example.untitled1` e os SHA-1/SHA-256
   dos certificados de desenvolvimento e produção nas configurações do Firebase.
   Consulte os certificados com `./gradlew signingReport` na pasta `android`.
   Atualize a configuração após cadastrar os certificados. Use um aparelho ou
   emulador com Google Play Services.
6. Para iOS/macOS, configure no `Info.plist` o URL scheme `REVERSED_CLIENT_ID`
   do `GoogleService-Info.plist`. No macOS, habilite Keychain Sharing.
   Se necessário, informe `GOOGLE_CLIENT_ID` e `GOOGLE_SERVER_CLIENT_ID` com
   `--dart-define`; o server client ID é o cliente OAuth Web do mesmo projeto.
7. Execute `flutter pub get` e reconstrua com `flutter run`.

Sem a configuração real, o app continua disponível offline e informa que o Firebase
precisa ser configurado. O login e a gravação remota precisam ser validados com seu
projeto e um dispositivo. Web, Linux e Windows não têm persistência acadêmica de
produção nesta entrega.

Referências: [configuração Flutter/Firebase](https://firebase.google.com/docs/flutter/setup)
e [autenticação Google](https://firebase.google.com/docs/auth/flutter/federated-auth).

## Perfil e CR geral

A aba **Perfil** do menu inferior permite editar nome, data de nascimento e
escola/faculdade. Esses campos ficam no SQLite da conta atual, também disponíveis
sem login. O esquema v2 acrescenta os campos sem apagar os dados existentes.
O nome é compartilhado com as configurações e a saudação inicial.

O **CR geral** é uma estimativa exibida em escala de 0 a 10 ou de 0 a 100.
Escolha a escala pelo botão de configuração no cartão do CR em **Início** ou **Perfil**.
O cálculo usa a soma das médias finais das disciplinas
multiplicadas pelas respectivas cargas horárias, dividida pela soma dessas cargas.
Cada média usa os pesos das avaliações. Inclui todos os períodos e reprovações;
exclui disciplinas sem avaliações, com notas pendentes ou sem carga horária.
Sem disciplinas elegíveis, exibe “Ainda sem CR”. As regras oficiais da instituição
podem diferir. Alterações nas notas ou disciplinas atualizam o indicador.

## Entrada, login e cadastro

Sem sessão, o aplicativo abre na tela **Entrar**, com e-mail/senha e Google.
**Não tenho conta. Cadastrar** abre o formulário com nome, nascimento, e-mail,
senha e confirmação. A senha exige pelo menos seis caracteres; políticas mais
restritivas configuradas no Firebase também são aplicadas pelo servidor.
As telas internas exigem sessão. Entrar ou cadastrar abre o painel; sair volta ao
login. A sessão persistida pula as telas de autenticação nas próximas aberturas.

Ative **E-mail/senha** e **Google** em **Firebase Authentication → Método de login**.
Publique novamente `firestore.rules`, que agora permite `birthDate` no documento
`users/{uid}`. Nome e nascimento do cadastro são salvos no perfil do Firestore e
preenchem os campos locais que ainda estiverem vazios. Valores locais já editados
são preservados. Edições posteriores na aba Perfil continuam locais nesta versão.
Senhas e confirmações nunca são salvas no SQLite ou no Firestore.
Se o perfil remoto falhar após criar a conta, a sessão permanece conectada e a
aba Perfil permite tentar salvar novamente, sem criar outra conta.

Testes automatizados usam um serviço de autenticação controlado; criação de conta
e login reais dependem dos provedores habilitados, das regras publicadas e de
validação em dispositivo Android com o projeto Firebase configurado.
