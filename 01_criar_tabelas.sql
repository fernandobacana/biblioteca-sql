-- =========================================================
-- Biblioteca - criação das tabelas (PostgreSQL)
-- Pode rodar de novo quantas vezes quiser: apaga e recria tudo
-- =========================================================

DROP TABLE IF EXISTS emprestimo, exemplar, livro_autor, livro, autor, editora, leitor CASCADE;

CREATE TABLE editora (
    id_editora  SERIAL PRIMARY KEY,
    nome        VARCHAR(80) NOT NULL UNIQUE,
    cidade      VARCHAR(60)
);

CREATE TABLE autor (
    id_autor    SERIAL PRIMARY KEY,
    nome        VARCHAR(100) NOT NULL
);

CREATE TABLE livro (
    id_livro        SERIAL PRIMARY KEY,
    titulo          VARCHAR(150) NOT NULL,
    ano_publicacao  INTEGER CHECK (ano_publicacao BETWEEN 1500 AND 2100),
    categoria       VARCHAR(40) NOT NULL,
    id_editora      INTEGER NOT NULL REFERENCES editora(id_editora)
);

-- um livro pode ter vários autores e um autor vários livros (N:N)
CREATE TABLE livro_autor (
    id_livro  INTEGER REFERENCES livro(id_livro) ON DELETE CASCADE,
    id_autor  INTEGER REFERENCES autor(id_autor),
    PRIMARY KEY (id_livro, id_autor)
);

-- cada cópia física do livro é um exemplar
CREATE TABLE exemplar (
    id_exemplar    SERIAL PRIMARY KEY,
    id_livro       INTEGER NOT NULL REFERENCES livro(id_livro),
    codigo_barras  VARCHAR(20) NOT NULL UNIQUE,
    situacao       VARCHAR(15) NOT NULL DEFAULT 'disponivel'
                   CHECK (situacao IN ('disponivel', 'emprestado', 'manutencao'))
);

CREATE TABLE leitor (
    id_leitor      SERIAL PRIMARY KEY,
    nome           VARCHAR(100) NOT NULL,
    email          VARCHAR(100) NOT NULL UNIQUE,
    curso          VARCHAR(60),
    data_cadastro  DATE NOT NULL DEFAULT CURRENT_DATE
);

CREATE TABLE emprestimo (
    id_emprestimo    SERIAL PRIMARY KEY,
    id_exemplar      INTEGER NOT NULL REFERENCES exemplar(id_exemplar),
    id_leitor        INTEGER NOT NULL REFERENCES leitor(id_leitor),
    data_emprestimo  DATE NOT NULL DEFAULT CURRENT_DATE,
    data_prevista    DATE NOT NULL,
    data_devolucao   DATE,   -- NULL = ainda não devolveu
    CHECK (data_prevista >= data_emprestimo),
    CHECK (data_devolucao IS NULL OR data_devolucao >= data_emprestimo)
);

-- índices pras buscas mais comuns
CREATE INDEX idx_emprestimo_leitor ON emprestimo(id_leitor);
CREATE INDEX idx_emprestimo_aberto ON emprestimo(data_devolucao) WHERE data_devolucao IS NULL;
