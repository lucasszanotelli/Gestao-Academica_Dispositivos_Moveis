import 'package:sqflite/sqflite.dart';

const databaseVersion = 3;

Future<void> createSchema(Database db, int version) async {
  final batch = db.batch();
  for (final statement in _statements) {
    batch.execute(statement);
  }
  await batch.commit(noResult: true);
}

const _statements = [
  '''CREATE TABLE periodos (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    nome TEXT NOT NULL CHECK(length(trim(nome)) > 0),
    data_inicio TEXT NOT NULL,
    data_fim TEXT NOT NULL CHECK(data_fim >= data_inicio),
    ativo INTEGER NOT NULL DEFAULT 0 CHECK(ativo IN (0,1))
  )''',
  'CREATE UNIQUE INDEX periodo_ativo_unico ON periodos(ativo) WHERE ativo = 1',
  '''CREATE TABLE disciplinas (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    periodo_id INTEGER NOT NULL REFERENCES periodos(id) ON DELETE CASCADE,
    nome TEXT NOT NULL CHECK(length(trim(nome)) > 0),
    professor TEXT,
    carga_horaria INTEGER CHECK(carga_horaria > 0),
    cor INTEGER NOT NULL,
    media_minima REAL NOT NULL CHECK(media_minima BETWEEN 0 AND 10)
  )''',
  'CREATE INDEX disciplinas_periodo ON disciplinas(periodo_id)',
  '''CREATE TABLE atividades (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    disciplina_id INTEGER NOT NULL REFERENCES disciplinas(id) ON DELETE CASCADE,
    titulo TEXT NOT NULL CHECK(length(trim(titulo)) > 0),
    descricao TEXT NOT NULL DEFAULT '',
    tipo TEXT NOT NULL CHECK(tipo IN ('trabalho','exercicio','projeto','leitura','seminario','outra')),
    data_entrega INTEGER NOT NULL,
    prioridade TEXT NOT NULL CHECK(prioridade IN ('baixa','media','alta')),
    concluida INTEGER NOT NULL DEFAULT 0 CHECK(concluida IN (0,1)),
    data_conclusao INTEGER,
    CHECK((concluida = 0 AND data_conclusao IS NULL) OR
          (concluida = 1 AND data_conclusao IS NOT NULL))
  )''',
  'CREATE INDEX atividades_disciplina_prazo ON atividades(disciplina_id, data_entrega)',
  '''CREATE TABLE avaliacoes (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    disciplina_id INTEGER NOT NULL REFERENCES disciplinas(id) ON DELETE CASCADE,
    titulo TEXT NOT NULL CHECK(length(trim(titulo)) > 0),
    tipo TEXT NOT NULL CHECK(tipo IN ('prova','trabalho','seminario','projeto','pratica','outros')),
    data_avaliacao INTEGER NOT NULL,
    peso REAL NOT NULL CHECK(peso > 0),
    nota REAL CHECK(nota BETWEEN 0 AND 10)
  )''',
  'CREATE INDEX avaliacoes_disciplina_data ON avaliacoes(disciplina_id, data_avaliacao)',
  '''CREATE TABLE configuracoes (
    id INTEGER PRIMARY KEY CHECK(id = 1),
    nome_usuario TEXT NOT NULL DEFAULT '',
    data_nascimento TEXT,
    instituicao TEXT NOT NULL DEFAULT '',
    tema TEXT NOT NULL DEFAULT 'automatico' CHECK(tema IN ('automatico','claro','escuro')),
    notificacoes_ativas INTEGER NOT NULL DEFAULT 0 CHECK(notificacoes_ativas IN (0,1)),
    antecedencia_lembrete INTEGER NOT NULL DEFAULT 24 CHECK(antecedencia_lembrete IN (1,24,72)),
    escala_cr INTEGER NOT NULL DEFAULT 10 CHECK(escala_cr IN (10,100))
  )''',
  'INSERT INTO configuracoes(id) VALUES(1)',
];

Future<void> upgradeSchema(Database db, int oldVersion, int newVersion) async {
  if (oldVersion < 2) {
    await db.execute(
      'ALTER TABLE configuracoes ADD COLUMN data_nascimento TEXT',
    );
    await db.execute(
      "ALTER TABLE configuracoes ADD COLUMN instituicao TEXT NOT NULL DEFAULT ''",
    );
  }
  if (oldVersion < 3) {
    await db.execute(
      'ALTER TABLE configuracoes ADD COLUMN escala_cr INTEGER NOT NULL DEFAULT 10 CHECK(escala_cr IN (10,100))',
    );
  }
}
