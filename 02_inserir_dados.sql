-- =========================================================
-- Dados de exemplo
-- Os livros são reais; leitores e empréstimos são inventados
-- =========================================================

INSERT INTO editora (nome, cidade) VALUES
    ('Penguin-Companhia',     'São Paulo'),       -- 1
    ('Record',                'Rio de Janeiro'),  -- 2
    ('Rocco',                 'Rio de Janeiro'),  -- 3
    ('Companhia das Letras',  'São Paulo'),       -- 4
    ('Pearson',               'São Paulo'),       -- 5
    ('Novatec',               'São Paulo'),       -- 6
    ('Elsevier',              'Rio de Janeiro');  -- 7

INSERT INTO autor (nome) VALUES
    ('Machado de Assis'),           -- 1
    ('Graciliano Ramos'),           -- 2
    ('Jorge Amado'),                -- 3
    ('Aluísio Azevedo'),            -- 4
    ('Clarice Lispector'),          -- 5
    ('João Guimarães Rosa'),        -- 6
    ('Ramez Elmasri'),              -- 7
    ('Shamkant B. Navathe'),        -- 8
    ('Nilo Ney Coutinho Menezes'),  -- 9
    ('Wes McKinney'),               -- 10
    ('Aditya Y. Bhargava'),         -- 11
    ('Thomas H. Cormen'),           -- 12
    ('Charles E. Leiserson'),       -- 13
    ('Ronald L. Rivest'),           -- 14
    ('Clifford Stein');             -- 15

INSERT INTO livro (titulo, ano_publicacao, categoria, id_editora) VALUES
    ('Dom Casmurro',                          1899, 'Literatura', 1),  -- 1
    ('Memórias Póstumas de Brás Cubas',       1881, 'Literatura', 1),  -- 2
    ('O Alienista',                           1882, 'Literatura', 1),  -- 3
    ('Vidas Secas',                           1938, 'Literatura', 2),  -- 4
    ('Capitães da Areia',                     1937, 'Literatura', 4),  -- 5
    ('O Cortiço',                             1890, 'Literatura', 1),  -- 6
    ('A Hora da Estrela',                     1977, 'Literatura', 3),  -- 7
    ('Grande Sertão: Veredas',                1956, 'Literatura', 4),  -- 8
    ('Sistemas de Banco de Dados',            2011, 'Computação', 5),  -- 9
    ('Introdução à Programação com Python',   2019, 'Computação', 6),  -- 10
    ('Python para Análise de Dados',          2018, 'Computação', 6),  -- 11
    ('Entendendo Algoritmos',                 2017, 'Computação', 6),  -- 12
    ('Algoritmos: Teoria e Prática',          2012, 'Computação', 7);  -- 13

INSERT INTO livro_autor (id_livro, id_autor) VALUES
    (1, 1), (2, 1), (3, 1), (4, 2), (5, 3), (6, 4), (7, 5), (8, 6),
    (9, 7), (9, 8),                         -- Elmasri e Navathe
    (10, 9), (11, 10), (12, 11),
    (13, 12), (13, 13), (13, 14), (13, 15); -- Cormen e cia

INSERT INTO exemplar (id_livro, codigo_barras, situacao) VALUES
    (1,  'BIB-0001', 'disponivel'),   -- 1
    (1,  'BIB-0002', 'disponivel'),   -- 2
    (2,  'BIB-0003', 'disponivel'),   -- 3
    (3,  'BIB-0004', 'disponivel'),   -- 4
    (4,  'BIB-0005', 'disponivel'),   -- 5
    (4,  'BIB-0006', 'emprestado'),   -- 6
    (5,  'BIB-0007', 'disponivel'),   -- 7
    (6,  'BIB-0008', 'disponivel'),   -- 8
    (7,  'BIB-0009', 'emprestado'),   -- 9
    (8,  'BIB-0010', 'disponivel'),   -- 10
    (9,  'BIB-0011', 'disponivel'),   -- 11
    (9,  'BIB-0012', 'disponivel'),   -- 12
    (9,  'BIB-0013', 'emprestado'),   -- 13
    (10, 'BIB-0014', 'emprestado'),   -- 14
    (10, 'BIB-0015', 'disponivel'),   -- 15
    (11, 'BIB-0016', 'emprestado'),   -- 16
    (12, 'BIB-0017', 'disponivel'),   -- 17
    (13, 'BIB-0018', 'manutencao');   -- 18

INSERT INTO leitor (nome, email, curso, data_cadastro) VALUES
    ('Ana Souza',        'ana.souza@exemplo.com',        'Ciência de Dados e IA',  '2026-02-10'),  -- 1
    ('Bruno Lima',       'bruno.lima@exemplo.com',       'Engenharia Elétrica',    '2026-02-12'),  -- 2
    ('Carla Mendes',     'carla.mendes@exemplo.com',     'Ciência de Dados e IA',  '2026-02-15'),  -- 3
    ('Diego Santos',     'diego.santos@exemplo.com',     'Administração',          '2026-03-01'),  -- 4
    ('Eduarda Rocha',    'eduarda.rocha@exemplo.com',    'Ciência da Computação',  '2026-03-05'),  -- 5
    ('Felipe Alves',     'felipe.alves@exemplo.com',     'Ciência de Dados e IA',  '2026-03-08'),  -- 6
    ('Gabriela Costa',   'gabriela.costa@exemplo.com',   'Engenharia Mecânica',    '2026-04-02'),  -- 7
    ('Henrique Dias',    'henrique.dias@exemplo.com',    'Ciência da Computação',  '2026-04-20');  -- 8

-- prazo padrão de 14 dias
INSERT INTO emprestimo (id_exemplar, id_leitor, data_emprestimo, data_prevista, data_devolucao) VALUES
    (1,  1, '2026-08-03', '2026-08-17', '2026-08-15'),
    (3,  1, '2026-08-20', '2026-09-03', '2026-09-06'),  -- 3 dias de atraso
    (4,  1, '2026-09-10', '2026-09-24', '2026-09-20'),
    (11, 3, '2026-08-05', '2026-08-19', '2026-08-19'),
    (14, 6, '2026-08-10', '2026-08-24', '2026-08-30'),  -- 6 dias de atraso
    (12, 6, '2026-09-01', '2026-09-15', '2026-09-12'),
    (5,  2, '2026-09-02', '2026-09-16', '2026-09-16'),
    (16, 3, '2026-09-15', '2026-09-29', '2026-10-08'),  -- 9 dias de atraso
    (17, 5, '2026-10-01', '2026-10-15', '2026-10-10'),
    (2,  3, '2026-10-05', '2026-10-19', '2026-10-17'),
    (7,  7, '2026-10-12', '2026-10-26', '2026-10-26'),
    (11, 8, '2026-10-20', '2026-11-03', '2026-11-01'),
    (3,  3, '2026-10-25', '2026-11-08', '2026-11-05'),
    -- ainda não devolvidos
    (13, 5, '2026-11-03', '2026-11-17', NULL),
    (9,  1, '2026-11-10', '2026-11-24', NULL),
    (14, 2, '2026-11-20', '2026-12-04', NULL),
    (16, 6, '2026-11-25', '2026-12-09', NULL),
    (6,  4, '2026-11-27', '2026-12-11', NULL);
